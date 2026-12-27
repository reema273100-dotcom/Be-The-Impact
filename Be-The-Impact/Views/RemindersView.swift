//
//  RemindersView.swift
//  Be-The-Impact
//

import SwiftUI

/// Onboarding step 1: explains the reminders before iOS asks for notification permission.
struct RemindersView: View {
    let onboarding: OnboardingViewModel

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                OnboardingHeader(step: 1, onBack: onboarding.backToWelcome)

                Text("Stay on track")
                    .font(.title.weight(.black))
                    .foregroundStyle(Color.ink)
                    .accessibilityAddTraits(.isHeader)

                Text("Get notifications that remind you to practice.")
                    .font(.body)
                    .foregroundStyle(Color.ink)

                // Only decoration, so at the largest text sizes it makes room for the explanation.
                if !typeSize.isAccessibilitySize {
                    Image(systemName: "bell")
                        .font(.system(size: 72, weight: .light))
                        .foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button("Continue") {
                Task { await onboarding.requestNotifications() }
            }
            .buttonStyle(FilledButtonStyle())
            .disabled(onboarding.isRequestingNotifications)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.screen)
        }
        .background(Color.screen)
    }
}

#Preview("English") {
    RemindersView(onboarding: OnboardingViewModel())
}

#Preview("Arabic") {
    RemindersView(onboarding: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}
