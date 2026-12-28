import SwiftData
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

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ScreenTitle(LocalizedStringKey(stance.name))

            CoachScreen(cameraManager: camera, coach: camera.coach, stanceNumber: stance.number)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 28))

            listeningBadge

            Button("Finish", action: finish).buttonStyle(FilledButtonStyle())
            Button("Stop without saving") { dismiss() }
                .buttonStyle(FilledButtonStyle(fill: .chip, text: .ink))
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .background(Color.screen)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Couldn't save this practice", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        }
        .onAppear {
            listener.onCommand = handle
            listener.start(language: AppText.language)
            if !hintPlayed {
                hintPlayed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { camera.coach.announceVoiceCommands() }
            }
        }
        .onDisappear { listener.stop() }
    }

    /// Shows that the coach is listening, and what can be said.
    @ViewBuilder private var listeningBadge: some View {
        switch listener.state {
        case .listening:
            Label("Listening: say help, repeat, next or stop", systemImage: "mic.fill")
                .font(.headline)
                .foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        case .unavailable(let reason):
            Label(reason, systemImage: "mic.slash.fill")
                .font(.headline)
                .foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        case .off:
            EmptyView()
        }
    }

    private func handle(_ command: VoiceCommand) {
        let coach = camera.coach
        switch command {
        case .help: coach.helpRequested()
        case .repeatLast: coach.repeatRequested()
        case .next: coach.nextRequested()
        case .stop:
            coach.stopSpeaking()
            listener.stop()
            if save() { closePractice?() ?? dismiss() }
        }
    }

    private func finish() {
        if save() { dismiss() }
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
