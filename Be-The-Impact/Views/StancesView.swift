import SwiftData
import SwiftUI

/// The moves of Heian Shodan, shown full screen. Each one opens its camera screen.
struct StancesView: View {
    @Query private var sessions: [PracticeSession]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenTitle(LocalizedStringKey(Kata.name))
                    .padding(.bottom, 8)
                ForEach(Kata.stances) { stance in
                    let isUnlocked = stance.isUnlocked(in: sessions)
                    NavigationLink {
                        StanceCameraView(stance: stance)
                    } label: {
                        StanceRow(stance: stance, timesPractised: sessions.count { $0.stanceNumber == stance.number },
                                  isLocked: !isUnlocked)
                    }
                    .disabled(!isUnlocked)
                    .buttonStyle(.plain)
                    .accessibilityInputLabels([Text(LocalizedStringKey(stance.name)), Text(verbatim: stance.name)])
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark") { dismiss() }
            }
        }
    }
}

private struct StanceRow: View {
    let stance: Stance
    let timesPractised: Int
    let isLocked: Bool

    var body: some View {
        HStack(spacing: 16) {
            Text(stance.number, format: .number)
                .font(.system(.title, weight: .black))
                .foregroundStyle(Color.onSignal)
                .frame(width: 60, height: 60)
                .background(Color.signal, in: .rect(cornerRadius: 18))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(stance.name))
                    .font(.title2.weight(.heavy))
                    .foregroundStyle(Color.ink)
                Text(LocalizedStringKey(stance.plainName))
                    .font(.headline)
                    .foregroundStyle(Color.ink)
                Group {
                    if isLocked {
                        Text("Locked. Do the move before it correctly first.")
                    } else if timesPractised == 0 {
                        Text("Not practiced yet")
                    } else {
                        Label {
                            Text("Practiced ^[\(timesPractised) time](inflect: true)")
                        } icon: {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accent)
                        }
                    }
                }
                .font(.subheadline)
                .foregroundStyle(Color.mutedText)
                .symbolRenderingMode(.palette)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: isLocked ? "lock.fill" : "chevron.forward")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.mutedText)
                .accessibilityHidden(true)
        }
        .padding(16)
        .frame(minHeight: 96)
        .background(Color.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Color.hairline, lineWidth: 1))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    NavigationStack { StancesView() }.modelContainer(DemoData.container)
}
#endif
