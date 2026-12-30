import SwiftUI
import UIKit

struct SettingsView: View {
    @AppStorage(SettingKey.speakingSpeed) private var speed = SpeakingSpeed.normal
    @AppStorage(SettingKey.voiceCues) private var voiceCues = true
    @AppStorage(SettingKey.sounds) private var sounds = true
    @AppStorage(SettingKey.vibration) private var vibration = false

    @State private var coach = CoachVoice()
    @State private var reminders = RemindersViewModel()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                ScreenTitle("Settings")

                section("Reminders") { remindersCard }

                section("Coach") {
                    VStack(spacing: 0) {
                        switchRow("Voice cues", isOn: $voiceCues,
                                  help: voiceCues ? "The coach speaks while you practice" : "The coach is silent. Instructions stay on screen")
                        divider
                        switchRow("Sounds", isOn: $sounds,
                                  help: sounds ? "A short tone when you get a step right" : "No tones")
                        divider
                        switchRow("Vibration", isOn: $vibration,
                                  help: vibration ? "You feel it only while holding the phone" : "No vibration")
                    }
                    .padding(.horizontal, 16)
                    .background(Color.card, in: .rect(cornerRadius: 20))
                }

                if voiceCues {
                    section("Speaking speed") {
                        SegmentedChoice(options: SpeakingSpeed.allCases, selection: $speed) {
                            switch $0 {
                            case .slow: "Slow"
                            case .normal: "Normal"
                            case .fast: "Fast"
                            }
                        }
                        Button("Hear the coach") { coach.playSample(language: AppText.language, speed: speed) }
                            .buttonStyle(OutlineButtonStyle())
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .onDisappear { coach.stop() }
        .task(id: scenePhase) {
            if scenePhase == .active { await reminders.refresh() }
        }
    }

    private var remindersCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: Binding(
                get: { reminders.isOn },
                set: { on in Task { await reminders.turn(on: on) } }
            )) {
                Text("Remind me to practice").font(.headline).foregroundStyle(Color.ink)
            }
            .tint(.switchOn)
            .frame(minHeight: 72)

            if reminders.isOn {
                divider
                VStack(alignment: .leading, spacing: 14) {
                    PracticeDaysCard(selection: reminders.days, onToggle: { reminders.toggle(day: $0) })
                    if reminders.days.isEmpty {
                        Text("Choose at least one day")
                            .font(.headline)
                            .foregroundStyle(Color.ink)
                    }
                    DatePicker(selection: Binding(get: { reminders.time }, set: { reminders.setTime($0) }),
                               displayedComponents: .hourAndMinute) {
                        Text("Time").font(.headline).foregroundStyle(Color.ink)
                    }
                    .frame(minHeight: 52)
                }
                .padding(.vertical, 16)
            }

            if reminders.isBlocked {
                divider
                VStack(alignment: .leading, spacing: 12) {
                    Text("Notifications are off for Kata Coach. Turn them on in iPhone Settings to get reminders.")
                        .font(.body)
                        .foregroundStyle(Color.ink)
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(OutlineButtonStyle())
                }
                .padding(.vertical, 16)
            }
        }
        .padding(.horizontal, 16)
        .background(Color.card, in: .rect(cornerRadius: 20))
    }

    private var divider: some View {
        Rectangle().fill(Color.hairline).frame(height: 1)
    }

    private func section<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline.weight(.heavy))
                .foregroundStyle(Color.ink)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func switchRow(_ title: LocalizedStringKey, isOn: Binding<Bool>, help: LocalizedStringKey) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline).foregroundStyle(Color.ink)
                Text(help).font(.subheadline).foregroundStyle(Color.mutedText)
            }
        }
        .tint(.switchOn)
        .padding(.vertical, 12)
        .frame(minHeight: 76)
    }
}

/// A row of choices. The chosen one is filled, has a dark frame and a tick. At the
/// largest text sizes the choices go under each other, so the text never shrinks.
private struct SegmentedChoice<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> LocalizedStringKey

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 6))
            : AnyLayout(HStackLayout(spacing: 6))
        layout {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button { selection = option } label: {
                    HStack(spacing: 6) {
                        if isSelected { Image(systemName: "checkmark").font(.subheadline.weight(.black)) }
                        Text(title(option)).font(.headline.weight(isSelected ? .heavy : .medium))
                    }
                    .foregroundStyle(isSelected ? Color.onSignal : Color.ink)
                    .padding(.horizontal, 6)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(isSelected ? Color.signal : .clear, in: .rect(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(isSelected ? Color.ink : .clear, lineWidth: 2))
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(6)
        .background(Color.card, in: .rect(cornerRadius: 18))
    }
}

#Preview {
    SettingsView()
}
