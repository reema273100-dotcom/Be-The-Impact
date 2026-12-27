//
//  OnboardingHeader.swift
//  Be-The-Impact
//

import SwiftUI

/// The top row of each onboarding step: an optional Back button and "Step 1 of 2".
struct OnboardingHeader: View {
    let step: Int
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
            Text("Step \(step) of \(2)")
                .font(.footnote)
                .foregroundStyle(Color.mutedText)
        }
        .frame(minHeight: 44)
    }
}
