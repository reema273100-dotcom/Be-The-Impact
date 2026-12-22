import SwiftUI

/// Colours from the HiFid Sketch document.
extension Color {
    static let night = Color(hex: 0x0E0F12)
    static let card = Color(hex: 0x1C1C1E)
    static let chip = Color(hex: 0x2C2C2E)
    static let hairline = Color(hex: 0x38383A)
    static let segment = Color(hex: 0x48484A)
    static let outline = Color(hex: 0x636366)
    static let mutedText = Color(hex: 0xA1A1A6)
    static let signal = Color(hex: 0xFFD400)
    static let signalDim = Color(hex: 0xA18601)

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
    var text: Color = .night

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.bold())
            .foregroundStyle(text)
            .multilineTextAlignment(.center)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(fill, in: .rect(cornerRadius: 12))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

struct ScreenTitle: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .font(.largeTitle.weight(.black))
            .foregroundStyle(.white)
            .accessibilityAddTraits(.isHeader)
    }
}

struct SectionLabel: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .font(.footnote.bold())
            .textCase(.uppercase)
            .foregroundStyle(Color.mutedText)
            .padding(.leading, 4)
            .accessibilityAddTraits(.isHeader)
    }
}

/// The yellow "selected" dot. Decorative: rows announce selection themselves.
struct RadioMark: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            if isSelected {
                Circle().fill(Color.signal)
                Circle().fill(Color.night).frame(width: 10, height: 10)
            } else {
                Circle().strokeBorder(Color.outline, lineWidth: 2)
            }
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}
