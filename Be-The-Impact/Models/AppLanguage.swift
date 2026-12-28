import SwiftUI

/// The app's language comes from the Coach language choice in Settings (Arabic by
/// default, English as the option), so screens, layout and the coach always match.
enum AppText {
    static var language: CoachLanguage {
        CoachLanguage(rawValue: UserDefaults.standard.string(forKey: SettingKey.coachLanguage) ?? "") ?? .arabic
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
        String(format: string(key), locale: Locale(identifier: language.rawValue), arguments: args)
    }
}

private struct AppLanguageModifier: ViewModifier {
    @AppStorage(SettingKey.coachLanguage) private var language = CoachLanguage.arabic

    func body(content: Content) -> some View {
        content
            .environment(\.locale, Locale(identifier: language.rawValue))
            .environment(\.layoutDirection, language == .arabic ? .rightToLeft : .leftToRight)
    }
}

extension View {
    /// Shows the app in the language picked in Settings, right to left for Arabic.
    func appLanguage() -> some View { modifier(AppLanguageModifier()) }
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
