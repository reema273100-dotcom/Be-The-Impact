import SwiftData
import SwiftUI

/// One stance with the live AI coach (from the KataCoachModel project).
/// Finish saves the practice so Progress keeps working.
struct StanceCameraView: View {
    let stance: Stance

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var startedAt = Date()
    @State private var saveFailed = false
    @StateObject private var camera = CameraPoseManager()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ScreenTitle(LocalizedStringKey(stance.name))

            CoachCameraView(cameraManager: camera, coach: camera.coach, stanceNumber: stance.number)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 28))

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
    }

    private func finish() {
        let session = PracticeSession(
            stanceNumber: stance.number,
            startedAt: startedAt,
            durationSeconds: Int(Date().timeIntervalSince(startedAt))
        )
        modelContext.insert(session)
        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.delete(session)
            saveFailed = true
        }
    }
}

#Preview {
    NavigationStack { StanceCameraView(stance: Kata.stances[0]) }
}
