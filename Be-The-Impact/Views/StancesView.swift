import SwiftUI
import SwiftData

struct StancesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedStance: Stance?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Choose a move to practice with live camera coaching.")
                    .font(.subheadline)
                    .foregroundStyle(Color.mutedText)
                    .padding(.bottom, 6)

                ForEach(Kata.stances) { stance in
                    Button {
                        selectedStance = stance
                    } label: {
                        HStack(spacing: 14) {
                            Text("\(stance.number)")
                                .font(.title2.weight(.black))
                                .foregroundStyle(Color.onSignal)
                                .frame(width: 44, height: 44)
                                .background(Color.signal, in: Circle())

                            VStack(alignment: .leading, spacing: 3) {
                                Text(stance.name)
                                    .font(.headline)
                                    .foregroundStyle(Color.ink)
                                if !stance.subtitle.isEmpty {
                                    Text(stance.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(Color.mutedText)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            Image(systemName: "camera.fill")
                                .font(.headline)
                                .foregroundStyle(Color.accent)
                        }
                        .padding(16)
                        .background(Color.card, in: .rect(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(Color.screen)
        .navigationTitle(Kata.name)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close") { dismiss() }
            }
        }
        .fullScreenCover(item: $selectedStance) { stance in
            PracticeCameraSheet(stance: stance)
        }
    }
}

/// Wraps your existing MediaPipe CoachScreen and saves the finished session to SwiftData.
private struct PracticeCameraSheet: View {
    let stance: Stance
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var cameraManager = CameraPoseManager()
    @State private var startedAt = Date()

    var body: some View {
        ZStack(alignment: .topTrailing) {
            CoachScreen(
                cameraManager: cameraManager,
                coach: cameraManager.coach
            )

            Button {
                let seconds = max(1, Int(Date().timeIntervalSince(startedAt)))
                let session = PracticeSession(
                    stanceNumber: stance.number,
                    startedAt: startedAt,
                    durationSeconds: seconds
                )
                modelContext.insert(session)
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(Color.black.opacity(0.65), in: Circle())
            }
            .padding(.top, 52)
            .padding(.trailing, 18)
            .accessibilityLabel("Finish and save \(stance.name)")
        }
        .onAppear {
            cameraManager.coach.start(stanceNumber: stance.number)
        }
    }
}
