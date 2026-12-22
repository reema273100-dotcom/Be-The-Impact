import Foundation

/// Keys for the choices saved on this iPhone with @AppStorage.
enum SettingKey {
    static let kata = "selectedKata"
    static let warmUp = "warmUp"
    static let coachLanguage = "coachLanguage"
    static let coachVoice = "coachVoice"
    static let speakingSpeed = "speakingSpeed"
    static let voiceCues = "voiceCues"
    static let sounds = "sounds"
    static let vibration = "vibration"
}

enum CoachLanguage: String, CaseIterable {
    case arabic = "ar"
    case english = "en"
}

enum SpeakingSpeed: String, CaseIterable {
    case slow, normal, fast
}
