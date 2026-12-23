import SwiftData
import SwiftUI

struct PracticeRequest: Identifiable {
    let id = UUID()
    let kata: Kata
    let warmUp: Bool
}

/// Stand-in for the live coaching screen. It times the practice and saves it
/// when the person taps Finish. Replace the middle with the camera and voice
/// coach, and keep `finish()` so Progress keeps working.
struct PracticeView: View {
    let request: PracticeRequest

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var startedAt = Date()
    @State private var saveFailed = false

    var body: some View {
        VStack(spacing: 24) {
            Text(request.kata.name)
                .font(.largeTitle.weight(.black))
                .accessibilityAddTraits(.isHeader)
            Text(request.warmUp ? "Warm-up, then kata" : "Kata")
                .font(.title3)
                .foregroundStyle(Color.mutedText)
            Spacer()
            Text(startedAt, style: .timer)
                .font(.system(size: 72, weight: .heavy))
                .monospacedDigit()
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .foregroundStyle(Color.signal)
            Text("Live coaching goes here")
                .foregroundStyle(Color.mutedText)
            Spacer()
            Button("Finish", action: finish).buttonStyle(FilledButtonStyle())
            Button("Stop without saving") { dismiss() }
                .buttonStyle(FilledButtonStyle(fill: .chip, text: .ink))
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Color.ink)
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.screen)
        .alert("Couldn't save this practice", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func finish() {
        let session = PracticeSession(
            kataID: request.kata.id,
            startedAt: startedAt,
            durationSeconds: Int(Date().timeIntervalSince(startedAt)),
            warmedUp: request.warmUp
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
