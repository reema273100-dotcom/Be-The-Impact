//
//  RootView.swift
//  Be-The-Impact
//

import SwiftUI

/// Decides what the app opens with: onboarding first, then the main app.
struct RootView: View {
    // Finishing isn't saved yet, so onboarding shows on every launch while it is being built.
    @State private var onboarding = OnboardingViewModel()

    var body: some View {
        Group {
            switch onboarding.step {
            case .welcome:
                WelcomeView(onContinue: onboarding.finishWelcome)
            case .level:
                LevelView(level: $onboarding.level, onContinue: onboarding.saveLevel)
            case .reminders:
                RemindersView(onboarding: onboarding)
            case .finished:
                ContentView()
            }
        }
        .onChange(of: onboarding.step) {
            // Tells VoiceOver to start from the top of the new screen.
            AccessibilityNotification.ScreenChanged().post()
        }
    }
}
