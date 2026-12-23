//
//  LevelView.swift
//  Be-The-Impact
//

import SwiftUI

/// Onboarding step 1: how much Kata the athlete already knows.
struct LevelView: View {
    @Binding var level: ExperienceLevel
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Step \(1) of \(3)")
                    .font(.footnote)
                    .foregroundStyle(Color.mutedText)
                    .frame(maxWidth: .infinity, alignment: .trailing)

                Text("What's your Kata experience?")
                    .font(.title.weight(.black))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)

                VStack(spacing: 12) {
                    ForEach(ExperienceLevel.allCases) { option in
                        LevelCard(option: option, isSelected: option == level) {
                            level = option
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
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

private struct LevelCard: View {
    let option: ExperienceLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(option.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(option.detail)
                        .font(.subheadline)
                        .foregroundStyle(Color.mutedText)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

                // The checkmark means the selection is never shown by color alone.
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(
                        isSelected ? Color.night : Color.mutedText,
                        isSelected ? Color.signal : Color.mutedText
                    )
                    .accessibilityHidden(true)
            }
            .padding(16)
            .background(Color.card, in: .rect(cornerRadius: 12))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12).strokeBorder(Color.signal, lineWidth: 2)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview("English") {
    @Previewable @State var level = ExperienceLevel.beginner
    LevelView(level: $level) {}
}

#Preview("Arabic") {
    @Previewable @State var level = ExperienceLevel.beginner
    LevelView(level: $level) {}
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}
