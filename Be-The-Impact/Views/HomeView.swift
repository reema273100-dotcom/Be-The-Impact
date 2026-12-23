import SwiftData
import SwiftUI

struct HomeView: View {
    @Query private var sessions: [PracticeSession]
    // Redraws on return to the app, so the greeting and week stay current.
    @Environment(\.scenePhase) private var scenePhase
    @State private var isPractising = false

    var body: some View {
        let _ = scenePhase
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ScreenTitle(greeting)
                PracticeHeroCard { isPractising = true }
                WeekCard(stats: PracticeStats(sessions: sessions))
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        // Full screen, so the tab bar is untouched and comes back on close.
        .fullScreenCover(isPresented: $isPractising) {
            NavigationStack { StancesView() }
        }
    }

    private var greeting: LocalizedStringKey {
        switch Calendar.current.component(.hour, from: .now) {
        case 4..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
    }
}

private struct PracticeHeroCard: View {
    let start: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .bottom, spacing: 0) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("YOUR KATA")
                        .font(.subheadline.weight(.heavy))
                        .tracking(1.5)
                    Text(Kata.name)
                        .font(.system(.largeTitle, weight: .black))
                        .fixedSize(horizontal: false, vertical: true)
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) { chips }
                        VStack(alignment: .leading, spacing: 8) { chips }
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)

                Image("KarateFigure")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 190)
                    .shadow(color: .black.opacity(0.35), radius: 12, y: 8)
                    .accessibilityHidden(true)
            }

            Button(action: start) {
                Label("Start Practice", systemImage: "play.fill")
            }
            .buttonStyle(FilledButtonStyle(fill: .heroButton, text: .onHeroButton))
            .accessibilityHint("Shows the \(Kata.stances.count) stances")
        }
        .padding(22)
        .background {
            ZStack {
                LinearGradient(colors: [.heroTop, .heroBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
                RadialGradient(colors: [Color.heroGlow.opacity(0.45), .clear],
                               center: .init(x: 0.85, y: 0.3), startRadius: 0, endRadius: 200)
            }
        }
        .clipShape(.rect(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Color.heroGlow.opacity(0.5), lineWidth: 1.5))
    }

    @ViewBuilder private var chips: some View {
        chip("\(Kata.stances.count) stances", systemImage: "figure.martial.arts")
        chip("\(Kata.moves) moves", systemImage: "list.number")
    }

    private func chip(_ text: LocalizedStringKey, systemImage: String) -> some View {
        Label(text, systemImage: systemImage)
            .font(.headline)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.black.opacity(0.25), in: .capsule)
    }
}

#if DEBUG
#Preview {
    HomeView().modelContainer(DemoData.container)
}
#endif
