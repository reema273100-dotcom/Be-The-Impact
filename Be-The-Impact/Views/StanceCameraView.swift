import SwiftData
import AudioToolbox
import SwiftUI

/// One move with Shaden's live AI coach (CoachScreen).
/// Finish saves the practice so Progress keeps working. The user can also say
/// help, repeat, next or stop (VoiceCommandListener).
struct StanceCameraView: View {
    let stance: Stance

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var startedAt = Date()
    @State private var saveFailed = false
    @StateObject private var camera = CameraPoseManager()
    @StateObject private var listener = VoiceCommandListener()
    @Environment(\.closePractice) private var closePractice
    @AppStorage("voiceCommandsHintPlayed") private var hintPlayed = false

    @State private var heard: String?

    var body: some View {
        CoachScreen(cameraManager: camera, coach: camera.coach, stanceNumber: stance.number, onStop: stop)
            .overlay(alignment: .top) { topBar }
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
            // VoiceOver reads the new screen first, then the coach starts.
            .task {
                if UIAccessibility.isVoiceOverRunning { camera.coach.giveWayToVoiceOver(for: 2.5) }
            }
            // When the user moves VoiceOver to something, VoiceOver reads it and the coach waits.
            .onReceive(NotificationCenter.default.publisher(for: UIAccessibility.elementFocusedNotification)) { _ in
                if UIAccessibility.isVoiceOverRunning { camera.coach.giveWayToVoiceOver(for: 2.5) }
            }
    }

    /// The move's name, and whether the coach is listening, on top of the camera.
    private var topBar: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(LocalizedStringKey(stance.name))
                .font(.title.bold())
                .foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            micBadge
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(.black.opacity(0.6), in: .rect(cornerRadius: 22))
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
        if save() { closePractice?() ?? dismiss() }
    }

    private func handle(_ command: VoiceCommand) {
        let coach = camera.coach
        showHeard(command)
        AudioServicesPlaySystemSound(1057)  // a short tick: "I heard you"
        switch command {
        case .help: coach.helpRequested()
        case .repeatLast: coach.repeatRequested()
        case .next: coach.nextRequested()
        case .stop: stop()
        }
    }

    /// Saves this practice. Returns false (and shows an alert) if it couldn't.
    private func save() -> Bool {
        let session = PracticeSession(
            stanceNumber: stance.number,
            startedAt: startedAt,
            durationSeconds: Int(Date().timeIntervalSince(startedAt))
        )
        modelContext.insert(session)
        do {
            try modelContext.save()
            return true
        } catch {
            modelContext.delete(session)
            saveFailed = true
            return false
        }
    }
}

#Preview {
    NavigationStack { StanceCameraView(stance: Kata.stances[0]) }
}
