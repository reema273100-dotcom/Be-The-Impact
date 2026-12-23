//
//  RemindersView.swift
//  Be-The-Impact
//

import SwiftUI
import UIKit

/// Onboarding step 1: the practice days, which set the weekly goal, and an optional reminder on them.
struct RemindersView: View {
    @Bindable var onboarding: OnboardingViewModel

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                OnboardingHeader(step: 1, onBack: onboarding.backToWelcome)

                Text("Practice reminders")
                    .font(.title.weight(.black))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)

                // Only decoration, so at the largest text sizes it makes room for the choices.
                if !typeSize.isAccessibilitySize {
                    Image(systemName: "bell")
                        .font(.system(size: 72, weight: .light))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                        .accessibilityHidden(true)
                }

                PracticeDaysCard(
                    selection: onboarding.practiceDays,
                    goal: onboarding.weeklyGoal,
                    onToggle: onboarding.togglePracticeDay
                )
                timeCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Button("Enable reminders") {
                    Task { await onboarding.enableReminders() }
                }
                .buttonStyle(FilledButtonStyle())
                .disabled(onboarding.practiceDays.isEmpty)
                .opacity(onboarding.practiceDays.isEmpty ? 0.4 : 1)

                Button("Not now", action: onboarding.skipReminders)
                    .buttonStyle(FilledButtonStyle(fill: .chip, text: .white))
            }
            .disabled(onboarding.isSavingReminder)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.night)
        }
        .background(Color.night)
        .preferredColorScheme(.dark)
        .alert("Notifications are off", isPresented: $onboarding.showsNotificationsOff) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
            Button("Continue without reminders", role: .cancel, action: onboarding.skipReminders)
        } message: {
            Text("To get reminders, turn on notifications for Kata Coach in Settings.")
        }
    }

    private var timeCard: some View {
        // At the largest text sizes the time moves below its label.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))

        return layout {
            Text("Remind me at")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityHidden(true)
            DatePicker("Remind me at", selection: $onboarding.reminderTime, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .tint(.signal)
        }
        .padding(16)
        .background(Color.card, in: .rect(cornerRadius: 12))
    }
}

#Preview("English") {
    RemindersView(onboarding: OnboardingViewModel())
}

#Preview("Arabic") {
    RemindersView(onboarding: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}
