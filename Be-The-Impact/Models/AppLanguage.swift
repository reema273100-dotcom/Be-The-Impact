import SwiftUI

/// The app's language is the one iOS uses for the app: the iPhone's language, or the choice in
/// iPhone Settings > Kata Coach > Language. The coach follows it, so its voice matches the screens.
enum AppText {
    static var language: CoachLanguage {
        Bundle.main.preferredLocalizations.first?.hasPrefix("ar") == true ? .arabic : .english
    }

    /// A line from the string catalog in the app's language, for places that need a
    /// plain String (spoken text, VoiceOver labels built in code).
    static func string(_ key: String) -> String {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return key }
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    /// Same, with a format such as "Score %lld".
    static func format(_ key: String, _ args: CVarArg...) -> String {
        String(format: string(key), locale: .current, arguments: args)
    }
}

/// Closes the whole practice and goes back to Home (used by the voice command "stop").
private struct ClosePracticeKey: EnvironmentKey {
    static let defaultValue: (() -> Void)? = nil
}

extension EnvironmentValues {
    var closePractice: (() -> Void)? {
        get { self[ClosePracticeKey.self] }
        set { self[ClosePracticeKey.self] = newValue }
    }
}
