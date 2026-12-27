//
//  ReminderScheduler.swift
//  Be-The-Impact
//

import Foundation
import UserNotifications

/// Behind a protocol so the view model can be tested without real notifications.
protocol ReminderScheduling {
    /// Shows the iOS prompt the first time. Returns false if notifications are not allowed.
    func requestPermission() async -> Bool
    /// Asks for permission if needed, then sets a weekly reminder for each weekday (1 is Sunday). Returns false if notifications are not allowed.
    func schedule(on weekdays: Set<Int>, hour: Int, minute: Int) async -> Bool
    func cancel()
}

struct ReminderScheduler: ReminderScheduling {
    func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) == true
    }

    func schedule(on weekdays: Set<Int>, hour: Int, minute: Int) async -> Bool {
        guard await requestPermission() else { return false }
        let center = UNUserNotificationCenter.current()

        let content = UNMutableNotificationContent()
        content.title = String(localized: "Time to practice")
        content.body = String(localized: "Your Kata practice is ready when you are.")
        content.sound = .default

        // Clears days that are no longer chosen.
        cancel()
        for weekday in weekdays {
            let time = DateComponents(hour: hour, minute: minute, weekday: weekday)
            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            let request = UNNotificationRequest(identifier: "practice-\(weekday)", content: content, trigger: trigger)
            guard (try? await center.add(request)) != nil else {
                cancel()
                return false
            }
        }
        return true
    }

    func cancel() {
        // Practice reminders are the only notifications this app schedules.
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
