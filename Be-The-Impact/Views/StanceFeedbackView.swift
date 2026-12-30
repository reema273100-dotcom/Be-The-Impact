import SwiftData
import SwiftUI

/// The coach's feedback for one stance, opened from Progress.
struct StanceFeedbackView: View {
    let stance: Stance

    @Query private var sessions: [PracticeSession]
    @AppStorage(SettingKey.coachVoice) private var voiceSlot = 0
    @AppStorage(SettingKey.speakingSpeed) private var speed = SpeakingSpeed.normal
    @State private var voice = CoachVoice()

    private var feedback: StanceFeedback? { StanceFeedbackStore.latest(for: stance) }
    private var timesPractised: Int { sessions.count { $0.stanceNumber == stance.number } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenTitle(LocalizedStringKey(stance.name))
                Text("Practiced ^[\(timesPractised) time](inflect: true)")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.ink)
                if let feedback {
                    scoreCard(feedback)
                    wentWell(feedback)
                    fixNext(feedback)
                    Button {
                        // With VoiceOver on, let VoiceOver say it so two voices don't overlap.
                        if UIAccessibility.isVoiceOverRunning {
                            AccessibilityNotification.Announcement(spokenText(feedback)).post()
                        } else {
                            voice.speak(spokenText(feedback), slot: voiceSlot, language: AppText.language, speed: speed)
                        }
                    } label: {
                        Label("Read it to me", systemImage: "speaker.wave.2.fill")
                    }
                    .buttonStyle(FilledButtonStyle())
                } else {
                    emptyState
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { voice.stop() }
    }

    private func scoreCard(_ feedback: StanceFeedback) -> some View {
        VStack(spacing: 14) {
            if feedback.isSample {
                Text("SAMPLE")
                    .font(.caption.weight(.heavy))
                    .tracking(1.5)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .overlay(Capsule().strokeBorder(Color.onHero, lineWidth: 2))
            }
            ZStack {
                Circle().stroke(Color.onHero.opacity(0.15), lineWidth: 22)
                Circle()
                    .trim(from: 0, to: CGFloat(feedback.score) / 100)
                    .stroke(Color.heroButton, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: -4) {
                    Text(feedback.score, format: .number)
                        .font(.system(size: 60, weight: .black, design: .rounded))
                    Text("of 100").font(.headline)
                }
            }
            .frame(width: 170, height: 170)
            .padding(11)
            Text(LocalizedStringKey(verdict(feedback.score)))
                .font(.title2.weight(.black))
        }
        .foregroundStyle(Color.onHero)
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(Color.heroFill, in: .rect(cornerRadius: 28))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel((feedback.isSample ? AppText.string("Sample.") + " " : "") + AppText.format("Score %lld of 100.", feedback.score) + " " + AppText.string(verdict(feedback.score)))
    }

    private func wentWell(_ feedback: StanceFeedback) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("What went well").font(.title3.weight(.heavy)).foregroundStyle(Color.ink)
            ForEach(feedback.wentWell, id: \.self) { line in
                Label {
                    Text(LocalizedStringKey(line)).font(.title3.weight(.semibold)).foregroundStyle(Color.ink)
                } icon: {
                    Image(systemName: "checkmark")
                        .font(.headline.weight(.black))
                        .foregroundStyle(Color.onSignal)
                        .frame(width: 36, height: 36)
                        .background(Color.signal, in: .circle)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }

    private func fixNext(_ feedback: StanceFeedback) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Fix next", systemImage: "arrow.turn.down.right")
                .font(.title3.weight(.heavy))
            Text(LocalizedStringKey(feedback.fixNext))
                .font(.title2.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color.ink)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Color.ink, lineWidth: 3))
        .accessibilityElement(children: .combine)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(Color.onSignal)
                .frame(width: 72, height: 72)
                .background(Color.signal, in: .rect(cornerRadius: 20))
                .accessibilityHidden(true)
            Text("No coach feedback yet")
                .font(.title2.weight(.black))
                .foregroundStyle(Color.ink)
            Text("Practice this stance with the camera. The coach's score, what went well and what to fix will show here.")
                .font(.title3)
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }

    private func verdict(_ score: Int) -> String {
        switch score {
        case 90...: "Excellent"
        case 75..<90: "Good form"
        default: "Keep practicing"
        }
    }

    private func spokenText(_ feedback: StanceFeedback) -> String {
        AppText.format("Score %lld.", feedback.score) + " "
            + AppText.string("Went well:") + " " + feedback.wentWell.map(AppText.string).joined(separator: ". ") + ". "
            + AppText.string("Fix next:") + " " + AppText.string(feedback.fixNext) + "."
    }
}

#if DEBUG
#Preview {
    NavigationStack { StanceFeedbackView(stance: Kata.stances[0]) }.modelContainer(DemoData.container)
}
#endif
