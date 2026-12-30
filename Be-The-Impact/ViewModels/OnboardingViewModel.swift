//
//  OnboardingViewModel.swift
//  Be-The-Impact
//

import Foundation
import Observation

/// Keeps track of the current onboarding screen and asks for the camera. Reminders ask for
/// their own permission in Settings.
@Observable
final class OnboardingViewModel {
    enum Step {
        case welcome, camera, finished
    }

    /// Set at the end of onboarding, so it shows only the first time.
    static let finishedKey = "hasFinishedOnboarding"

    private(set) var step: Step
    var showsCameraOff = false
    private(set) var isRequestingCamera = false

    private let defaults: UserDefaults
    private let camera: CameraPermitting

    init(
        defaults: UserDefaults = .standard,
        camera: CameraPermitting = CameraPermission()
    ) {
        self.defaults = defaults
        self.camera = camera
        step = defaults.bool(forKey: Self.finishedKey) ? .finished : .welcome
    }

    func finishWelcome() {
        step = .camera
    }

    func backToWelcome() {
        step = .welcome
    }

    func allowCamera() async {
        guard !isRequestingCamera else { return }
        isRequestingCamera = true
        defer { isRequestingCamera = false }

        if await camera.request() {
            finishCamera()
        } else {
            showsCameraOff = true
        }
    }

    /// Also used for "Continue without camera": iOS keeps the camera permission itself.
    func finishCamera() {
        defaults.set(true, forKey: Self.finishedKey)
        step = .finished
    }
}
