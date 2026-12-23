import SwiftUI

/// The stances of Heian Shodan. Each one opens its camera screen.
struct StancesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ScreenTitle(LocalizedStringKey(Kata.name))
                Text("Choose a stance to practise")
                    .font(.title3)
                    .foregroundStyle(Color.mutedText)
                    .padding(.bottom, 12)
                ForEach(Kata.stances) { stance in
                    NavigationLink {
                        StanceCameraView(stance: stance)
                    } label: {
                        StanceRow(stance: stance)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct StanceRow: View {
    let stance: Stance

    var body: some View {
        HStack(spacing: 16) {
            Text(stance.number, format: .number)
                .font(.title2.weight(.heavy))
                .foregroundStyle(Color.onSignal)
                .frame(width: 52, height: 52)
                .background(Color.signal, in: .circle)
                .accessibilityHidden(true)
            Text(stance.name)
                .font(.title3.bold())
                .foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.forward")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.mutedText)
                .accessibilityHidden(true)
        }
        .padding(16)
        .frame(minHeight: 88)
        .background(Color.card, in: .rect(cornerRadius: 16))
        .contentShape(.rect)
    }
}

#Preview {
    NavigationStack { StancesView() }
}
