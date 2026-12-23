//
//  WelcomeView.swift
//  Be-The-Impact
//

import SwiftUI

/// The first onboarding screen: what the app does, in three points.
struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 48) {
                Text("Welcome to\nKata Coach")
                    .font(.title.weight(.black))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: 32) {
                    FeatureRow(
                        icon: "speaker.wave.2",
                        title: "Real-time voice guidance",
                        detail: "Short spoken cues as you move."
                    )
                    FeatureRow(
                        icon: "figure.martial.arts",
                        title: "Learn and practice Kata",
                        detail: "Step-by-step moves to sharpen your technique."
                    )
                    FeatureRow(
                        icon: "camera.viewfinder",
                        title: "Movement feedback",
                        detail: "Your camera checks your form, on your device only."
                    )
                }
                .frame(maxWidth: 320)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.top, 72)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button("Continue", action: onContinue)
                .buttonStyle(FilledButtonStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.night)
        }
        .background(Color.night)
        .preferredColorScheme(.dark)
    }
}

private struct FeatureRow: View {
    let icon: String
    let title: LocalizedStringKey
    let detail: LocalizedStringKey

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // At the largest text sizes the icon moves above the text to give it the full width.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))

        layout {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(minWidth: 36)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Color.mutedText)
            }
        }
        // VoiceOver reads each point as one item.
        .accessibilityElement(children: .combine)
    }
}

#Preview("English") {
    WelcomeView {}
}

#Preview("Arabic") {
    WelcomeView {}
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}
