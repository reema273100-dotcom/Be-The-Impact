//
//  RootView.swift
//  Be-The-Impact
//

import SwiftUI

/// Decides what the app opens with: onboarding first, then the main app.
struct RootView: View {
    // Not saved yet, so Welcome shows on every launch while onboarding is being built.
    @State private var isOnboarding = true

    var body: some View {
        if isOnboarding {
            WelcomeView { isOnboarding = false }
        } else {
            ContentView()
        }
    }
}
