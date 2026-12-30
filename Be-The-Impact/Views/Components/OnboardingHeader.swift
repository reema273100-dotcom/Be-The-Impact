//
//  OnboardingHeader.swift
//  Be-The-Impact
//

import SwiftUI

/// The top row of an onboarding screen: an optional Back button.
struct OnboardingHeader: View {
    var onBack: (() -> Void)?

    var body: some View {
        HStack {
            if let onBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.backward")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.ink)
                        .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
            }
            Spacer()
        }
        .frame(minHeight: 44)
    }
}
