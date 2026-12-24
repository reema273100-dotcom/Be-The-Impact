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

            // Camera placeholder: intentionally empty. The AI camera goes here.
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.card)
                .overlay(ViewfinderCorners().stroke(Color.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round)).padding(18))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement()
                .accessibilityLabel("Camera area")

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

/// Four corner brackets, like a camera viewfinder.
private struct ViewfinderCorners: Shape {
    func path(in rect: CGRect) -> Path {
        let length = min(rect.width, rect.height) * 0.14
        var path = Path()
        for (corner, dx, dy) in [
            (CGPoint(x: rect.minX, y: rect.minY), 1.0, 1.0),
            (CGPoint(x: rect.maxX, y: rect.minY), -1.0, 1.0),
            (CGPoint(x: rect.minX, y: rect.maxY), 1.0, -1.0),
            (CGPoint(x: rect.maxX, y: rect.maxY), -1.0, -1.0),
        ] {
            path.move(to: CGPoint(x: corner.x, y: corner.y + dy * length))
            path.addLine(to: corner)
            path.addLine(to: CGPoint(x: corner.x + dx * length, y: corner.y))
        }
        return path
    }
}

#Preview {
    NavigationStack { StanceCameraView(stance: Kata.stances[0]) }
}
