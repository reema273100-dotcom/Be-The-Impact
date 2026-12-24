import SwiftData
import SwiftUI

/// The stances of Heian Shodan, shown full screen. Each one opens its camera screen.
struct StancesView: View {
    @Query private var sessions: [PracticeSession]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenTitle(LocalizedStringKey(Kata.name))
                Text("Pick a stance. The camera will watch and coach you.")
                    .font(.title3)
                    .foregroundStyle(Color.mutedText)
                    .padding(.bottom, 10)
                ForEach(Kata.stances) { stance in
                    NavigationLink {
                        StanceCameraView(stance: stance)
                    } label: {
                        StanceRow(stance: stance, timesPractised: sessions.count { $0.stanceNumber == stance.number })
                    }
                    .buttonStyle(.plain)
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

    var body: some View {
        HStack(spacing: 16) {
            Text(stance.number, format: .number)
                .font(.system(.title, weight: .black))
                .foregroundStyle(Color.onSignal)
                .frame(width: 60, height: 60)
                .background(Color.signal, in: .rect(cornerRadius: 18))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(stance.name)
                    .font(.title3.bold())
                    .foregroundStyle(Color.ink)
                Group {
                    if timesPractised == 0 {
                        Text("Not practised yet")
                    } else {
                        Label {
                            Text("Practised ^[\(timesPractised) time](inflect: true)")
                        } icon: {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.signal)
                        }
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(timesPractised == 0 ? Color.mutedText : Color.ink)
                .symbolRenderingMode(.palette)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.forward")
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
