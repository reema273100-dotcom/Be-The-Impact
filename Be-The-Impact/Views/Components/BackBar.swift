import SwiftUI

/// A big Back button for screens opened from Home, in the app's own language
/// (the system one follows the phone's language instead). It sits at the leading
/// edge: the right in Arabic, the left in English. VoiceOver's two-finger scrub
/// also goes back.
struct BackBar: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Label("Back", systemImage: "chevron.backward")
                            .font(.title3.weight(.heavy))
                            .foregroundStyle(Color.ink)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 56)
                            .background(Color.card, in: .capsule)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .background(Color.screen)
            }
            .accessibilityAction(.escape) { dismiss() }
    }
}

extension View {
    func backBar() -> some View { modifier(BackBar()) }
}
