//
//  FeedbackViewModel.swift
//  Be-The-Impact
//
//  Created by Lujain on 14/07/1448 AH.
//
import Foundation
import Observation

@Observable
class FeedbackViewModel {

    // MARK: - Overall Performance

    var accuracy: Int = 90

    var performanceStatus: String {
        switch accuracy {

        case 90...100:
            return "Excellent"

        case 75..<90:
            return "Good performance"

        case 50..<75:
            return "Needs improvement"

        default:
            return "Requires practice"
        }
    }

    // MARK: - What Went Well

    var wentWell: [Feedback] = [

        Feedback(
            stance: "Stance 1",
            title: nil,
            description: "Your starting position was correct."
        )
    ]

    // MARK: - Areas to Improve

    var areasToImprove: [Feedback] = [

        Feedback(
            stance: "Stance 2",
            title: "Left knee position",
            description: "Your left knee was bent too much."
        ),

        Feedback(
            stance: "Stance 2",
            title: "Standing direction",
            description: "Improve your standing direction toward the left."
        )
    ]
}
