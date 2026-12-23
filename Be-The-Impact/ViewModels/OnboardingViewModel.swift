//
//  OnboardingViewModel.swift
//  Be-The-Impact
//

import Foundation
import Observation

/// Keeps track of the current onboarding screen and the athlete's answers.
@Observable
final class OnboardingViewModel {
    enum Step {
        case welcome, level, finished
    }

    static let levelKey = "experienceLevel"

    private(set) var step = Step.welcome
    var level: ExperienceLevel

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        level = defaults.string(forKey: Self.levelKey).flatMap(ExperienceLevel.init) ?? .beginner
    }

    func finishWelcome() {
        step = .level
    }

    func saveLevel() {
        defaults.set(level.rawValue, forKey: Self.levelKey)
        // Reminders and Camera access come next once they are built.
        step = .finished
    }
}
