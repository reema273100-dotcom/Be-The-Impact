//
//  SessionSummaryView.swift
//
//
//  Created by Lujain on 13/07/1448 AH.
//
import SwiftUI

struct SessionSummaryView: View {

    @State private var viewModel = SessionSummaryViewModel()

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Adaptive Colors

    private var backgroundColor: Color {
        colorScheme == .dark
        ? Color(red: 16/255, green: 17/255, blue: 19/255)
        : Color(.systemBackground)
    }

    private var cardColor: Color {
        colorScheme == .dark
        ? Color(red: 28/255, green: 28/255, blue: 30/255)
        : Color(.secondarySystemBackground)
    }

    private var secondaryButtonColor: Color {
        colorScheme == .dark
        ? Color(red: 44/255, green: 44/255, blue: 46/255)
        : Color(.secondarySystemBackground)
    }

    private var positiveColor: Color {
        colorScheme == .dark
        ? Color(red: 48/255, green: 209/255, blue: 88/255)
        : Color(red: 0, green: 108/255, blue: 53/255)
    }

    private let brandColor = Color(
        red: 1,
        green: 212/255,
        blue: 0
    )

    // MARK: - Body

    var body: some View {

        NavigationStack {

            GeometryReader { geometry in

                ScrollView {

                    VStack(spacing: 10) {

                        // MARK: - Session Complete

                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 48))
                            .foregroundStyle(positiveColor)
                            .padding(.bottom, 8)
                            .accessibilityHidden(true)

                        Text("Great work!")
                            .font(.title2)
                            .fontWeight(.black)
                            .multilineTextAlignment(.center)
                            .accessibilityAddTraits(.isHeader)

                        Text("Kata session complete")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        // MARK: - Session Summary

                        Text("Session summary")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 16)
                            .padding(.bottom, 4)
                            .accessibilityAddTraits(.isHeader)

                        summaryCards

                        // MARK: - Focus for Next Time

                        VStack(alignment: .leading, spacing: 10) {

                            Text("Focus for next time")
                                .font(.headline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .accessibilityAddTraits(.isHeader)

                            Text(
                                viewModel.summary.focusPoints
                                    .joined(separator: "\n")
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)

                            Divider()
                                .padding(.vertical, 2)

                            NavigationLink {

                                feedbackView()

                            } label: {

                                HStack {

                                    Text("View feedback")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.secondary)
                                        .accessibilityHidden(true)
                                }
                                .foregroundStyle(.primary)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(
                                "Opens your detailed Kata performance feedback"
                            )
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(cardColor)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        // MARK: - Session Saved

                        if viewModel.summary.isSaved {

                            HStack {

                                Image(systemName: "checkmark.circle")
                                    .accessibilityHidden(true)

                                Text("Session saved")
                            }
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                            .accessibilityElement(children: .combine)
                        }

                        Spacer(minLength: 24)

                        // MARK: - Done Button

                        Button {

                            // Add Done navigation action

                        } label: {

                            Text("Done")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundStyle(.black)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 54)
                                .background(brandColor)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 16)
                                )
                        }
                        .buttonStyle(.plain)

                        // MARK: - Practise Again Button

                        Button {

                            // Add practice navigation action

                        } label: {

                            Text("Practise again")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 54)
                                .background(secondaryButtonColor)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 16)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(
                        minHeight: max(0, geometry.size.height - 36)
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 12)
                }
            }
            .background(backgroundColor.ignoresSafeArea())
        }
    }

    // MARK: - Responsive Summary Cards

    private var summaryCards: some View {

        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(spacing: 8))

        return layout {

            summaryCard(
                number: viewModel.summary.movements,
                title: "Movements"
            )

            summaryCard(
                number: viewModel.summary.repetitions,
                title: "Repetitions"
            )

            summaryCard(
                number: viewModel.summary.corrections,
                title: "Corrections"
            )
        }
    }

    // MARK: - Reusable Summary Card

    private func summaryCard(
        number: Int,
        title: String
    ) -> some View {

        VStack(spacing: 6) {

            Text("\(number)")
                .font(.title2)
                .fontWeight(.black)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 76)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text("\(number)"))
    }
}

// MARK: - Previews

#Preview("Dark Mode") {
    SessionSummaryView()
        .preferredColorScheme(.dark)
}

#Preview("Light Mode") {
    SessionSummaryView()
        .preferredColorScheme(.light)
}

#Preview("Accessibility Text Size") {
    SessionSummaryView()
        .preferredColorScheme(.dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
