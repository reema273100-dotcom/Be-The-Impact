import Foundation
import Observation

/// The practice reminders in Settings: on or off, the days, and the time.
@Observable
final class RemindersViewModel {
    private(set) var isOn: Bool
    /// Weekday numbers, where 1 is Sunday.
    private(set) var days: Set<Int>
    /// Minutes after midnight.
    private(set) var minutes: Int
    /// The user wants reminders, but notifications are off for the app in iPhone Settings.
    private(set) var isBlocked = false

    private let defaults: UserDefaults
    private let scheduler: ReminderScheduling
    private var lastUpdate: Task<Void, Never>?

    init(defaults: UserDefaults = .standard, scheduler: ReminderScheduling = ReminderScheduler()) {
        self.defaults = defaults
        self.scheduler = scheduler
        isOn = defaults.bool(forKey: SettingKey.remindersOn)
        days = Set(defaults.array(forKey: SettingKey.reminderDays) as? [Int] ?? [2, 4, 6])
        minutes = defaults.object(forKey: SettingKey.reminderMinutes) as? Int ?? 17 * 60
    }

    /// The time as a date, which is what the time picker needs.
    var time: Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    func turn(on: Bool) async {
        guard on else {
            isBlocked = false
            setOn(false)
            return
        }
        // iOS shows its question only the first time. After that it returns the earlier answer.
        let allowed = await scheduler.requestPermission()
        isBlocked = !allowed
        setOn(allowed)
    }

    func toggle(day: Int) {
        if days.contains(day) { days.remove(day) } else { days.insert(day) }
        defaults.set(days.sorted(), forKey: SettingKey.reminderDays)
        update()
    }

    func setTime(_ date: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        minutes = (parts.hour ?? 17) * 60 + (parts.minute ?? 0)
        defaults.set(minutes, forKey: SettingKey.reminderMinutes)
        update()
    }

    /// Call when Settings opens: the user may have changed the permission on the iPhone.
    func refresh() async {
        let allowed = await scheduler.isAllowed()
        if isOn, !allowed {
            isBlocked = true
            setOn(false)
        } else if allowed {
            isBlocked = false
        }
    }

    /// Sets the notifications again from the current choices, also after a language change.
    /// Each update waits for the one before it, so quick taps can't leave old days behind.
    func update() {
        let previous = lastUpdate
        lastUpdate = Task {
            await previous?.value
            guard isOn, !days.isEmpty else {
                scheduler.cancel()
                return
            }
            _ = await scheduler.schedule(on: days, hour: minutes / 60, minute: minutes % 60)
        }
    }

    private func setOn(_ on: Bool) {
        isOn = on
        defaults.set(on, forKey: SettingKey.remindersOn)
        update()
    }
}
