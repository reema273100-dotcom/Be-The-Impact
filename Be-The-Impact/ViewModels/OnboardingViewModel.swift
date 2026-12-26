//
//  OnboardingViewModel.swift
//  Be-The-Impact
//

import Foundation
import Observation

/// Keeps track of the current onboarding screen and asks for the permissions the app needs.
@Observable
final class OnboardingViewModel {
    enum Step {
        case welcome, reminders, camera, finished
    }

    /// Set at the end of onboarding, so it shows only the first time.
    static let finishedKey = "hasFinishedOnboarding"

    private(set) var step: Step
    private(set) var isRequestingNotifications = false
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
    }

    func finishWelcome() {
        step = .reminders
    }

    func backToWelcome() {
        step = .welcome
    }

    /// Allow and Don't Allow both lead to the camera step: iOS keeps the answer itself.
    func requestNotifications() async {
        guard !isRequestingNotifications else { return }
        isRequestingNotifications = true
        defer { isRequestingNotifications = false }

        _ = await reminders.requestPermission()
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

    /// Also used for "Continue without camera": iOS keeps the camera permission itself.
    func finishCamera() {
        defaults.set(true, forKey: Self.finishedKey)
        step = .finished
    }
}
