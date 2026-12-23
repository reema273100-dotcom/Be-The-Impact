import SwiftData
import SwiftUI

/// One stance. The empty area is where the AI camera goes (built by a
/// teammate). Finish saves the practice so Progress keeps working.
struct StanceCameraView: View {
    let stance: Stance

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var startedAt = Date()
    @State private var saveFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ScreenTitle(LocalizedStringKey(stance.name))

            // Camera placeholder: intentionally empty.
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(Color.outline, style: StrokeStyle(lineWidth: 2, dash: [10, 8]))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel("Camera area")

            Button("Finish", action: finish).buttonStyle(FilledButtonStyle())
            Button("Stop without saving") { dismiss() }
                .buttonStyle(FilledButtonStyle(fill: .chip, text: .ink))
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .background(Color.screen)
        .toolbar(.hidden, for: .tabBar)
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
