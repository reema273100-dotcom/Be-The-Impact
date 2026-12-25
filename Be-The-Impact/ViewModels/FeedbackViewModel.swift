//
//  FeedbackViewModel.swift
//  Be-The-Impact
//
//  Created by Lujain on 14/07/1448 AH.

import Foundation
import Observation

// MARK: - Performance Level

enum PerformanceLevel: String {

    case excellent = "Excellent"
    case good = "Good performance"
    case needsImprovement = "Needs improvement"
    case requiresPractice = "Requires practice"
}

@Observable
class FeedbackViewModel {

    // MARK: - Overall Performance

    var accuracy: Int = 90

    var performanceLevel: PerformanceLevel {

        switch accuracy {

        case 90...100:
            return .excellent

        case 75..<90:
            return .good

        case 50..<75:
            return .needsImprovement

        default:
            return .requiresPractice
        }
    }

    var performanceStatus: String {
        performanceLevel.rawValue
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
