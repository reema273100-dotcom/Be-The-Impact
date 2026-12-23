//
//  ExperienceLevel.swift
//  Be-The-Impact
//

import Foundation

/// How much Kata the athlete already knows. The raw value is what gets saved, so don't rename the cases.
enum ExperienceLevel: String, CaseIterable, Identifiable {
    case beginner, intermediate, advanced

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .beginner: "Beginner"
        case .intermediate: "Intermediate"
        case .advanced: "Advanced"
        }
    }

    var detail: LocalizedStringResource {
        switch self {
        case .beginner: "I'm new to Kata."
        case .intermediate: "I know some Kata movements."
        case .advanced: "I can perform complete Kata sequences."
        }
    }
}
