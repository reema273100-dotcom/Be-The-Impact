import Foundation

/// Keys for the choices saved on this iPhone with @AppStorage.
enum SettingKey {
    static let coachVoice = "coachVoice"
    static let speakingSpeed = "speakingSpeed"
    static let voiceCues = "voiceCues"
    static let sounds = "sounds"
    static let vibration = "vibration"
    static let remindersOn = "remindersOn"
    static let reminderDays = "reminderDays"
    static let reminderMinutes = "reminderMinutes"

    /// Reads a switch outside a view. `default` is used until the user changes it.
    static func isOn(_ key: String, default defaultValue: Bool) -> Bool {
        UserDefaults.standard.object(forKey: key) as? Bool ?? defaultValue
    }
}

enum CoachLanguage: String {
    case arabic = "ar"
    case english = "en"
}

enum SpeakingSpeed: String, CaseIterable {
    case slow, normal, fast

    /// How fast a recording plays. The pitch stays the same.
    var recordingRate: Float {
        switch self {
        case .slow: 0.85
        case .normal: 1
        case .fast: 1.2
        }
    }
}
