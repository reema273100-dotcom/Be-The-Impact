//
//  feedback.swift
//
//
//  Created by Lujain on 13/07/1448 AH.
//
import SwiftUI

struct feedbackView: View {

    @State private var viewModel = FeedbackViewModel()

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @ScaledMetric(relativeTo: .largeTitle)
    private var circleSize: CGFloat = 132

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

    private var positiveColor: Color {
        colorScheme == .dark
        ? Color(red: 48/255, green: 209/255, blue: 88/255)
        : Color(red: 0, green: 108/255, blue: 53/255)
    }

    private var improvementColor: Color {
        colorScheme == .dark
        ? Color(red: 1, green: 212/255, blue: 0)
        : Color(red: 128/255, green: 95/255, blue: 0)
    }

    // MARK: - Performance Color

    private var performanceColor: Color {

        switch viewModel.performanceLevel {

        case .excellent:
            return positiveColor

        case .good:
            return improvementColor

        case .needsImprovement:
            return colorScheme == .dark
                ? .orange
                : Color(red: 160/255, green: 65/255, blue: 0)

        case .requiresPractice:
            return colorScheme == .dark
                ? Color(red: 1, green: 105/255, blue: 97/255)
                : Color(red: 180/255, green: 0, blue: 0)
        }
    }

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 12) {

                // MARK: - Page Title

                Text("Kata feedback")
                    .font(.title2)
                    .fontWeight(.black)
                    .accessibilityAddTraits(.isHeader)

                // MARK: - Overall Performance

                VStack(spacing: 12) {

                    if dynamicTypeSize.isAccessibilitySize {

                        progressCircle
                            .frame(width: 120, height: 120)

                        performanceText

                    } else {

                        ZStack {

                            progressCircle

                            performanceText
                        }
                        .frame(
                            width: circleSize,
                            height: circleSize
                        )
                    }

                    Text(viewModel.performanceStatus)
                        .font(.headline)
                        .foregroundStyle(performanceColor)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Overall performance")
                .accessibilityValue(
                    "\(viewModel.accuracy) percent, \(viewModel.performanceStatus)"
                )

                // MARK: - What Went Well

                Text("What went well")
                    .font(.headline)
                    .padding(.top, 16)
                    .padding(.bottom, 4)
                    .accessibilityAddTraits(.isHeader)

                ForEach(viewModel.wentWell) { feedback in

                    feedbackCard(
                        feedback: feedback,
                        icon: "checkmark.circle",
                        color: positiveColor
                    )
                }

                // MARK: - Areas to Improve

                Text("Areas to improve")
                    .font(.headline)
                    .padding(.top, 16)
                    .padding(.bottom, 4)
                    .accessibilityAddTraits(.isHeader)

                ForEach(viewModel.areasToImprove) { feedback in

                    feedbackCard(
                        feedback: feedback,
                        icon: "target",
                        color: improvementColor
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(backgroundColor.ignoresSafeArea())
    }

    // MARK: - Progress Circle

    private var progressCircle: some View {

        ZStack {

            Circle()
                .stroke(
                    Color.primary.opacity(0.15),
                    lineWidth: 10
                )

            Circle()
                .trim(
                    from: 0,
                    to: CGFloat(
                        min(max(viewModel.accuracy, 0), 100)
                    ) / 100
                )
                .stroke(
                    performanceColor,
                    style: StrokeStyle(
                        lineWidth: 10,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
        }
        .accessibilityHidden(true)
    }

    // MARK: - Performance Text

    private var performanceText: some View {

        VStack(spacing: 4) {

            Text("\(viewModel.accuracy)%")
                .font(.largeTitle)
                .fontWeight(.black)

            Text("Performance")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }

    // MARK: - Reusable Feedback Card

    private func feedbackCard(
        feedback: Feedback,
        icon: String,
        color: Color
    ) -> some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {

                Text(feedback.stance)
                    .font(.headline)

                if let title = feedback.title {

                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                Text(feedback.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews

#Preview("Dark Mode") {
    feedbackView()
        .preferredColorScheme(.dark)
}

#Preview("Light Mode") {
    feedbackView()
        .preferredColorScheme(.light)
}

#Preview("Accessibility Text Size") {
    feedbackView()
        .preferredColorScheme(.dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
