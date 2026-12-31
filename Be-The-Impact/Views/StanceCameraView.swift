import SwiftData
import AudioToolbox
import SwiftUI

/// One move with Shaden's live AI coach (CoachScreen).
/// A practice is saved when the move is finished; Stop goes back without saving. The
/// user can also say help, repeat, next or stop (VoiceCommandListener).
struct StanceCameraView: View {
    @State private var stance: Stance

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.verticalSizeClass) private var height
    @State private var startedAt = Date()
    @State private var saveFailed = false
    @StateObject private var camera = CameraPoseManager()
    @StateObject private var listener = VoiceCommandListener()
    @Environment(\.closePractice) private var closePractice
    @AppStorage("voiceCommandsHintPlayed") private var hintPlayed = false

    @State private var heard: String?
    @State private var showFeedback = false
    /// Whether the move after this one is open.
    @State private var nextUnlocked = false

    init(stance: Stance) {
        _stance = State(initialValue: stance)
    }

    var body: some View {
        CoachScreen(cameraManager: camera, coach: camera.coach, stance: stance, nextStance: nextUnlocked ? stance.next : nil,
                    onStop: stop, onFinish: finish, onStart: start,
                    onFeedback: {
                        camera.coach.stopSpeaking()
                        showFeedback = true
                    })
            .sheet(isPresented: $showFeedback) {
                NavigationStack {
                    StanceFeedbackView(stance: stance)
                        .toolbar {
                            Button("Done") { showFeedback = false }
                        }
                }
            }
            .overlay(alignment: .top) {
                HStack(spacing: 0) {
                    topBar
                    // Sideways, the instruction panel has the other half of the screen.
                    if height == .compact { Color.clear.frame(height: 1) }
                }
            }
            .background(Color.black)
            .toolbar(.hidden, for: .navigationBar)
            .alert("Couldn't save this practice", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            }
            .onAppear {
                listener.onCommand = handle
                listener.onNotUnderstood = { camera.coach.sayLine("not_caught") }
                listener.isCoachSpeaking = { camera.coach.isCurrentlySpeaking }
                listener.isCoachSayingCommands = { camera.coach.isSayingCommandWords }
                listener.start(language: AppText.language)
                if !hintPlayed {
                    hintPlayed = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { camera.coach.announceVoiceCommands() }
                }
            }
            .onDisappear { listener.stop() }

    }

    /// The move's name, and whether the coach is listening, on top of the camera.
    private var topBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizedStringKey(stance.name))
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                Text(LocalizedStringKey(stance.plainName)).font(.headline)
            }
            .foregroundStyle(.white)
            Spacer(minLength: 8)
            micBadge
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.black.opacity(0.7), in: .rect(cornerRadius: 22))
        .padding(.horizontal, 12)
        .padding(.top, 4)
    }

    @ViewBuilder private var micBadge: some View {
        if let heard {
            Label(heard, systemImage: "ear.fill")
                .font(.title3.bold())
                .foregroundStyle(.black)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(Color.signal, in: .capsule)
                .accessibilityHidden(true)
        } else {
            switch listener.state {
            case .listening:
                Image(systemName: "mic.fill")
                    .font(.title2.bold())
                    .foregroundStyle(.black)
                    .frame(width: 48, height: 48)
                    .background(Color.signal, in: .circle)
                    .accessibilityLabel(Text("Listening: say help, repeat, next or stop"))
            case .unavailable(let reason):
                Image(systemName: "mic.slash.fill")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color.white.opacity(0.25), in: .circle)
                    .accessibilityLabel(Text(reason))
            case .off:
                EmptyView()
            }
        }
    }

    private func showHeard(_ command: VoiceCommand) {
        let word = switch command {
        case .help: "Help"
        case .repeatLast: "Repeat"
        case .next: "Next"
        case .stop: "Stop"
        }
        heard = AppText.string(word)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { heard = nil }
    }

    private func stop() {
        camera.coach.stopSpeaking()
        listener.stop()
        closePractice?() ?? dismiss()
    }

    private func start(_ stance: Stance) {
        self.stance = stance
        startedAt = Date()
        refreshLock(for: stance)
        camera.coach.start(stanceNumber: stance.number)
    }

    /// The move is finished. It counts if the user really did at least one step, and
    /// didn't skip them all with "next".
    private func finish() {
        if camera.coach.passedAStep { save() }
        refreshLock(for: stance)
        if stance.next != nil, !nextUnlocked, !camera.coach.report.isPassed {
            // A short wait, so it follows the coach's "well done" and isn't cut off.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { camera.coach.sayLine("locked") }
        }
    }

    private func refreshLock(for stance: Stance) {
        let sessions = (try? modelContext.fetch(FetchDescriptor<PracticeSession>())) ?? []
        nextUnlocked = stance.next?.isUnlocked(in: sessions) ?? false
    }

    private func handle(_ command: VoiceCommand) {
        let coach = camera.coach
        showHeard(command)
        if SettingKey.isOn(SettingKey.sounds, default: true) {
            AudioServicesPlaySystemSound(1057)  // a short tick: "I heard you"
        }
        switch command {
        case .help: coach.helpRequested()
        case .repeatLast: coach.repeatRequested()
        case .next:
            if coach.currentStage != .completed {
                coach.nextRequested()
            } else if let next = stance.next {
                if nextUnlocked { start(next) } else { coach.sayLine("locked", interrupting: true) }
            }
        case .stop: stop()
        }
    }

    /// Saves this practice, or shows an alert if it couldn't.
    private func save() {
        let session = PracticeSession(
            stanceNumber: stance.number,
            startedAt: startedAt,
            durationSeconds: Int(Date().timeIntervalSince(startedAt))
        )
        let report = camera.coach.report
        session.score = report.score
        session.moveSeconds = report.seconds
        session.wentWell = report.wentWell
        session.toFix = report.corrections.map(\.line)
        session.toFixSteps = report.corrections.map(\.step)
        modelContext.insert(session)
        do {
            try modelContext.save()
        } catch {
            modelContext.delete(session)
            saveFailed = true
        }
    }
}

#Preview {
    NavigationStack { StanceCameraView(stance: Kata.stances[0]) }
}
