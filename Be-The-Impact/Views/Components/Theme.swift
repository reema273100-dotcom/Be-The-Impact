import SwiftUI

/// Colours from the HiFid Sketch document for dark mode, and white and
/// orange for light mode (design mentor feedback, 23 Dec). Every text pairing
/// meets WCAG AA contrast in both modes.
extension Color {
    /// Screen background.
    static let screen = Color(light: 0xFFFFFF, dark: 0x0E0F12)
    /// Old name for `screen`, kept so screens written with it still work.
    static let night = screen
    static let card = Color(light: 0xF4F4F6, dark: 0x1C1C1E)
    static let chip = Color(light: 0xE6E6EB, dark: 0x2C2C2E, contrastLight: 0xD1D1D6, contrastDark: 0x48484A)
    static let hairline = Color(light: 0xD4D4DA, dark: 0x38383A, contrastLight: 0x8E8E93, contrastDark: 0x8E8E93)
    static let segment = Color(light: 0xFFEB80, dark: 0x48484A)
    /// Unselected rings and empty days: 3:1 against cards in both modes.
    static let outline = Color(light: 0x76767F, dark: 0x707075, contrastLight: 0x3A3A40, contrastDark: 0xB0B0B5)
    /// Main text.
    static let ink = Color(light: 0x111111, dark: 0xFFFFFF)
    static let mutedText = Color(light: 0x55555C, dark: 0xA1A1A6, contrastLight: 0x2C2C30, contrastDark: 0xE5E5EA)
    /// Signal yellow in both modes, always with near-black text on it. Used
    /// as a fill for buttons, badges and practised days.
    static let signal = Color(light: 0xFFD400, dark: 0xFFD400)
    /// Text and icons that sit on the accent.
    static let onSignal = Color(light: 0x0E0F12, dark: 0x0E0F12)
    /// Days already practised this week.
    static let signalSoft = Color(light: 0xFFEB80, dark: 0xA18601)
    /// For icons, outlines and the selected tab: yellow is too pale on
    /// white, so light mode uses near-black.
    static let accent = Color(light: 0x111111, dark: 0xFFD400)
    /// The bar while a pose is right and held: 3:1 against the screen in both modes.
    static let holdGreen = Color(light: 0x1E8E3E, dark: 0x30D158)
    /// A switch that is on. Its knob is white, so dark mode needs green, not yellow.
    static let switchOn = Color(light: 0x111111, dark: 0x248A3D)
    static let onSignalSoft = Color(light: 0x111111, dark: 0x0E0F12)

    /// The practice card on Home: flat orange in light mode, graphite in dark.
    static let heroFill = Color(light: 0xFFD400, dark: 0xFFD400)
    static let onHero = Color(light: 0x0E0F12, dark: 0x0E0F12)
    static let heroButton = Color(light: 0x0E0F12, dark: 0x0E0F12)
    static let onHeroButton = Color(light: 0xFFFFFF, dark: 0xFFFFFF)

    init(light: UInt32, dark: UInt32) {
        self.init(light: light, dark: dark, contrastLight: light, contrastDark: dark)
    }

    /// Like `init(light:dark:)`, with stronger colours for Increase Contrast.
    init(light: UInt32, dark: UInt32, contrastLight: UInt32, contrastDark: UInt32) {
        self.init(uiColor: UIColor { traits in
            let high = traits.accessibilityContrast == .high
            let isDark = traits.userInterfaceStyle == .dark
            return UIColor(Color(hex: isDark ? (high ? contrastDark : dark) : (high ? contrastLight : light)))
        })
    }

    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

struct FilledButtonStyle: ButtonStyle {
    var fill: Color = .signal
    var text: Color = .onSignal

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.bold())
            .foregroundStyle(text)
            .multilineTextAlignment(.center)
            .padding(.vertical, 18)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(fill, in: .rect(cornerRadius: 16))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// The second choice beside a filled button: only a frame.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.bold())
            .foregroundStyle(Color.ink)
            .multilineTextAlignment(.center)
            .padding(.vertical, 14)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 64)
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.ink, lineWidth: 2))
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct ScreenTitle: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .font(.largeTitle.weight(.black))
            .foregroundStyle(Color.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

struct SectionLabel: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.heavy))
            .textCase(.uppercase)
            .foregroundStyle(Color.ink)
            .padding(.leading, 4)
            .accessibilityAddTraits(.isHeader)
    }
}

/// The "selected" dot. Decorative: rows announce selection themselves.
struct RadioMark: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            if isSelected {
                Circle().fill(Color.signal)
                Circle().strokeBorder(Color.accent, lineWidth: 2)
                Circle().fill(Color.onSignal).frame(width: 12, height: 12)
            } else {
                Circle().strokeBorder(Color.outline, lineWidth: 2.5)
            }
        }
        .frame(width: 30, height: 30)
        .accessibilityHidden(true)
    }
}
