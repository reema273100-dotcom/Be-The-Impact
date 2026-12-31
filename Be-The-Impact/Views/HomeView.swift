import SwiftData
import SwiftUI

struct HomeView: View {
    @Query private var sessions: [PracticeSession]
    // Redraws on return to the app, so the greeting and week stay current.
    @Environment(\.scenePhase) private var scenePhase
    @State private var isPractising = false
    @State private var showProgress = false
    @State private var showSettings = false

    var body: some View {
        let _ = scenePhase
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack(alignment: .top, spacing: 12) {
                    ScreenTitle(greeting)
                    Spacer(minLength: 0)
                    settingsButton
                }
                PracticeHeroCard(isFirstTime: sessions.isEmpty) { isPractising = true }
                if sessions.isEmpty {
                    Button { showProgress = true } label: { firstTimeCard }
                        .buttonStyle(.plain)
                        .accessibilityHint(Text("Opens Progress"))
                } else {
                    WeekCard(stats: PracticeStats(sessions: sessions), action: { showProgress = true })
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showProgress) {
            ProgressScreen { showProgress = false }.backBar()
        }
        .navigationDestination(isPresented: $showSettings) {
            SettingsView().backBar()
        }
        // Full screen, so Home is untouched and comes back on close.
        .fullScreenCover(isPresented: $isPractising) {
            NavigationStack { StancesView() }
                .environment(\.closePractice, { isPractising = false })
        }
    }

    /// At the top of Home on the title's line: the left in Arabic (as designed),
    /// the right in English (mirrored, as iOS does). VoiceOver says "Settings, button"
    /// right after the greeting.
    private var settingsButton: some View {
        Button { showSettings = true } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.ink)
                .frame(width: 60, height: 60)
                .background(Color.card, in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Settings"))
        .accessibilityRemoveTraits(.isImage)
    }

    private var firstTimeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your practice days will show here").font(.title3.weight(.heavy))
            Text("Finish one move to start counting.").font(.body)
        }
        .foregroundStyle(Color.ink)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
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
    let isFirstTime: Bool
    let start: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Your kata")
                    .font(.headline)
                Text(LocalizedStringKey(Kata.name))
                    .font(.system(.largeTitle, weight: .black))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Color.onHero)
            .accessibilityElement(children: .combine)

            Button(action: start) {
                Label(isFirstTime ? "Start your first move" : "Start Practice", systemImage: "play.fill")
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
