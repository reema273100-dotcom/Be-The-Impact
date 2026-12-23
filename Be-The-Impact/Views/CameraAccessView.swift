//
//  CameraAccessView.swift
//  Be-The-Impact
//

import SwiftUI
import UIKit

/// Onboarding step 2: explains why the app needs the camera before iOS asks for permission.
struct CameraAccessView: View {
    @Bindable var onboarding: OnboardingViewModel

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                OnboardingHeader(step: 2, onBack: onboarding.backToReminders)

                Text("Camera access")
                    .font(.title.weight(.black))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)

                VStack(spacing: 24) {
                    // Only decoration, so at the largest text sizes it makes room for the explanation.
                    if !typeSize.isAccessibilitySize {
                        Image(systemName: "camera")
                            .font(.system(size: 72, weight: .light))
                            .foregroundStyle(.white)
                            .accessibilityHidden(true)
                    }

                    Text("Your camera checks your form, on your device only.")
                        .font(.body)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, typeSize.isAccessibilitySize ? 16 : 48)
                .frame(maxWidth: .infinity)
                .background(Color.card, in: .rect(cornerRadius: 12))
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Button("Allow camera") {
                    Task { await onboarding.allowCamera() }
                }
                .buttonStyle(FilledButtonStyle())

                Button("Not now", action: onboarding.finishCamera)
                    .buttonStyle(FilledButtonStyle(fill: .chip, text: .white))
            }
            .disabled(onboarding.isRequestingCamera)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.night)
        }
        .background(Color.night)
        .preferredColorScheme(.dark)
        .alert("Camera is off", isPresented: $onboarding.showsCameraOff) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button("Continue without camera", role: .cancel, action: onboarding.finishCamera)
        } message: {
            Text("To get movement feedback, turn on the camera for Kata Coach in Settings.")
        }
    }
}

#Preview("English") {
    CameraAccessView(onboarding: OnboardingViewModel())
}

#Preview("Arabic") {
    CameraAccessView(onboarding: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}
