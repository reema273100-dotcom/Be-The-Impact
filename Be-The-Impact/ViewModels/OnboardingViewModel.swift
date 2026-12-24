//
//  OnboardingViewModel.swift
//  Be-The-Impact
//

import Foundation
import Observation

/// Keeps track of the current onboarding screen and the athlete's answers.
@Observable
final class OnboardingViewModel {
    enum Step {
        case welcome, reminders, camera, finished
    }

    /// Set at the end of onboarding, so it shows only the first time.
    static let finishedKey = "hasFinishedOnboarding"
    /// The reminder time, saved as minutes after midnight. Missing when reminders are off.
    static let reminderKey = "reminderMinutes"
    /// The chosen practice days as `Calendar` weekday numbers: 1 is Sunday, 7 is Saturday.
    static let practiceDaysKey = "practiceDays"
    /// How many days a week the athlete wants to practice. Missing when no days were chosen.
    static let weeklyGoalKey = "weeklyGoal"

    private(set) var step: Step
    private(set) var practiceDays: Set<Int>
    var weeklyGoal: Int { practiceDays.count }
    var reminderTime: Date
    var showsNotificationsOff = false
    private(set) var isSavingReminder = false
    var showsCameraOff = false
    private(set) var isRequestingCamera = false

    private let defaults: UserDefaults
    private let reminders: ReminderScheduling
    private let camera: CameraPermitting

    init(
        defaults: UserDefaults = .standard,
        reminders: ReminderScheduling = ReminderScheduler(),
        camera: CameraPermitting = CameraPermission()
    ) {
        self.defaults = defaults
        self.reminders = reminders
        self.camera = camera
        step = defaults.bool(forKey: Self.finishedKey) ? .finished : .welcome

        practiceDays = Set(defaults.array(forKey: Self.practiceDaysKey) as? [Int] ?? [])

        let isSaved = defaults.object(forKey: Self.reminderKey) != nil
        let minutes = isSaved ? defaults.integer(forKey: Self.reminderKey) : 18 * 60
        reminderTime = Calendar.current.date(
            bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now
        ) ?? .now
    }

    func finishWelcome() {
        step = .reminders
    }

    func backToWelcome() {
        step = .welcome
    }

    func togglePracticeDay(_ weekday: Int) {
        if practiceDays.remove(weekday) == nil { practiceDays.insert(weekday) }
    }

    func enableReminders() async {
        guard !isSavingReminder, !practiceDays.isEmpty else { return }
        isSavingReminder = true
        defer { isSavingReminder = false }

        let time = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let hour = time.hour ?? 18, minute = time.minute ?? 0
        if await reminders.schedule(on: practiceDays, hour: hour, minute: minute) {
            defaults.set(hour * 60 + minute, forKey: Self.reminderKey)
            finishReminders()
        } else {
            showsNotificationsOff = true
        }
    }

    func skipReminders() {
        reminders.cancel()
        defaults.removeObject(forKey: Self.reminderKey)
        finishReminders()
    }

    private func finishReminders() {
        // The goal counts even without reminders, so the days are saved either way.
        if practiceDays.isEmpty {
            defaults.removeObject(forKey: Self.practiceDaysKey)
            defaults.removeObject(forKey: Self.weeklyGoalKey)
        } else {
            defaults.set(practiceDays.sorted(), forKey: Self.practiceDaysKey)
            defaults.set(weeklyGoal, forKey: Self.weeklyGoalKey)
        }
        step = .camera
    }

    func backToReminders() {
        step = .reminders
    }

    func allowCamera() async {
        guard !isRequestingCamera else { return }
        isRequestingCamera = true
        defer { isRequestingCamera = false }

        if await camera.request() {
            finishCamera()
        } else {
            showsCameraOff = true
        }
    }

    /// Also used for "Not now": iOS keeps the camera permission itself.
    func finishCamera() {
        defaults.set(true, forKey: Self.finishedKey)
        step = .finished
    }
}
