//
//  feedback.swift
//
//
//  Created by Lujain on 13/07/1448 AH.
//
import SwiftUI

struct feedbackView: View {

    @State private var viewModel = FeedbackViewModel()

    // MARK: - Performance Color

    private var performanceColor: Color {

        switch viewModel.accuracy {

        case 90...100:
            return .green

        case 75..<90:
            return Color(red: 1, green: 212/255, blue: 0)

        case 50..<75:
            return .orange

        default:
            return .red
        }
    }

    // MARK: - Body

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            // MARK: - Page Title

            Text("Kata feedback")
                .font(.system(size: 26, weight: .black))
                .accessibilityAddTraits(.isHeader)

            // MARK: - Overall Performance

            VStack(spacing: 12) {

                ZStack {

                    // Circle Background

                    Circle()
                        .stroke(
                            Color(red: 44/255, green: 44/255, blue: 46/255),
                            lineWidth: 10
                        )

                    // Progress Circle

                    Circle()
                        .trim(
                            from: 0,
                            to: CGFloat(viewModel.accuracy) / 100
                        )
                        .stroke(
                            performanceColor,
                            style: StrokeStyle(
                                lineWidth: 10,
                                lineCap: .round
                            )
                        )
                        .rotationEffect(.degrees(-90))

                    // Accuracy Percentage

                    VStack(spacing: 4) {

                        Text("\(viewModel.accuracy)%")
                            .font(.system(size: 32, weight: .black))

                        Text("Accuracy")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 120, height: 120)

                // Performance Status

                Text(viewModel.performanceStatus)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(performanceColor)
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
                .font(.system(size: 17, weight: .semibold))
                .padding(.top, 16)
                .padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)

            ForEach(viewModel.wentWell) { feedback in

                feedbackCard(
                    feedback: feedback,
                    icon: "checkmark.circle",
                    color: .green
                )
            }

            // MARK: - Areas to Improve

            Text("Areas to improve")
                .font(.system(size: 17, weight: .semibold))
                .padding(.top, 16)
                .padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)

            ForEach(viewModel.areasToImprove) { feedback in

                feedbackCard(
                    feedback: feedback,
                    icon: "target",
                    color: Color(red: 1, green: 212/255, blue: 0)
                )
            }

            Spacer()

         
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 12)
        .background(
            Color(red: 16/255, green: 17/255, blue: 19/255)
                .ignoresSafeArea()
        )
    }

    // MARK: - Reusable Feedback Card

    private func feedbackCard(
        feedback: Feedback,
        icon: String,
        color: Color
    ) -> some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(color)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {

                Text(feedback.stance)
                    .font(.system(size: 17, weight: .semibold))

                if let title = feedback.title {

                    Text(title)
                        .font(.system(size: 15, weight: .medium))
                }

                Text(feedback.description)
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 28/255, green: 28/255, blue: 30/255))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview

#Preview {
    feedbackView()
        .preferredColorScheme(.dark)
}
