import SwiftUI

struct SettingsView: View {
    @AppStorage(SettingKey.coachLanguage) private var language = CoachLanguage.arabic
    @AppStorage(SettingKey.coachVoice) private var voiceSlot = 0
    @AppStorage(SettingKey.speakingSpeed) private var speed = SpeakingSpeed.normal
    @AppStorage(SettingKey.voiceCues) private var voiceCues = true
    @AppStorage(SettingKey.sounds) private var sounds = true
    @AppStorage(SettingKey.vibration) private var vibration = false

    @State private var coach = CoachVoice()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ScreenTitle("Settings")

                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("Coach language")
                    SegmentedChoice(options: CoachLanguage.allCases, selection: $language) {
                        switch $0 {
                        case .arabic: "العربية"
                        case .english: "English"
                        }
                    }
                    
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("Coach voice")
                    VStack(spacing: 0) {
                        voiceRow(slot: 0)
                        divider
                        voiceRow(slot: 1)
                    }
                    .background(Color.card, in: .rect(cornerRadius: 12))
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("Speaking speed")
                    SegmentedChoice(options: SpeakingSpeed.allCases, selection: $speed) {
                        switch $0 {
                        case .slow: "Slow"
                        case .normal: "Normal"
                        case .fast: "Fast"
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("Feedback")
                    VStack(spacing: 0) {
                        feedbackRow("Voice cues", isOn: $voiceCues)
                        divider
                        feedbackRow("Sounds", isOn: $sounds)
                        divider
                        feedbackRow("Vibration", isOn: $vibration)
                    }
                    .background(Color.card, in: .rect(cornerRadius: 12))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .onDisappear { coach.stop() }
    }

    private var divider: some View {
        Rectangle().fill(Color.hairline).frame(height: 1).padding(.leading, 16)
    }

    private func voiceRow(slot: Int) -> some View {
        HStack(spacing: 16) {
            Button { voiceSlot = slot } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Voice \(slot + 1)").font(.body).foregroundStyle(Color.ink)
                    Text(language == .arabic ? "Natural · Arabic" : "Natural · English")
                        .font(.footnote)
                        .foregroundStyle(Color.mutedText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .accessibilityAddTraits(voiceSlot == slot ? .isSelected : [])

            Button {
                coach.playSample(slot: slot, language: language, speed: speed)
            } label: {
                Image(systemName: "play.fill").font(.title3)
                    .foregroundStyle(Color.ink)
                    .frame(width: 60, height: 60)
                    .background(Color.chip, in: .circle)
                    .overlay(Circle().strokeBorder(Color.ink, lineWidth: 2))
            }
            .accessibilityLabel("Play sample of voice \(slot + 1)")

            // A larger touch target for the same choice; VoiceOver uses the name.
            Button { voiceSlot = slot } label: {
                RadioMark(isSelected: voiceSlot == slot).frame(width: 60, height: 60)
                    .contentShape(.rect)
            }
            .accessibilityHidden(true)
        }
        .buttonStyle(.plain)
        .padding(.leading, 16)
        .padding(.trailing, 6)
        .padding(.vertical, 10)
    }

    private func feedbackRow(_ title: LocalizedStringKey, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .foregroundStyle(Color.ink)
            .tint(.accent)
            .padding(.horizontal, 16)
            .frame(minHeight: 64)
    }
}

private struct SegmentedChoice<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> LocalizedStringKey

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button { selection = option } label: {
                    Text(title(option))
                        .font(.subheadline.weight(isSelected ? .bold : .medium))
                        .foregroundStyle(Color.ink)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .padding(.horizontal, 4)
                        .frame(maxWidth: .infinity, minHeight: 58)
                        .background(isSelected ? Color.segment : .clear, in: .rect(cornerRadius: 8))
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Color.card, in: .rect(cornerRadius: 10))
    }
}

#Preview {
    SettingsView()
}
