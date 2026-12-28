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
                .appLanguage()
                .environment(\.closePractice, { isPractising = false })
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
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 12) {
                Text("YOUR KATA")
                    .font(.subheadline.weight(.heavy))
                    .tracking(1.5)
                Text(LocalizedStringKey(Kata.name))
                    .font(.system(.largeTitle, weight: .black))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Color.onHero)
            .accessibilityElement(children: .combine)

            Button(action: start) {
                Label("Start Practice", systemImage: "play.fill")
            }
            .buttonStyle(FilledButtonStyle(fill: .heroButton, text: .onHeroButton))
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.heroFill, in: .rect(cornerRadius: 28))
    }
}

#if DEBUG
#Preview {
    HomeView().modelContainer(DemoData.container)
}
#endif
