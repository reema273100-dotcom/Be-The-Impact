import SwiftData
import SwiftUI

struct HomeView: View {
    @Query private var sessions: [PracticeSession]
    // Redraws on return to the app, so the greeting and week stay current.
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let _ = scenePhase
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    ScreenTitle(greeting)
                    practiceCard
                    WeekCard(stats: PracticeStats(sessions: sessions))
                }
                .padding(.horizontal, 20)
                .padding(.top, 32)
                .padding(.bottom, 24)
            }
            .background(Color.screen)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var practiceCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your kata")
                    .font(.headline)
                    .foregroundStyle(Color.mutedText)
                Text(Kata.name)
                    .font(.largeTitle.weight(.heavy))
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Label("\(Kata.stances.count) stances", systemImage: "figure.martial.arts")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.ink)
            }
            .accessibilityElement(children: .combine)

            NavigationLink {
                StancesView()
            } label: {
                Label("Start Practice", systemImage: "play.fill")
            }
            .buttonStyle(FilledButtonStyle())
            .accessibilityHint("Shows the \(Kata.stances.count) stances")
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Color.signal, lineWidth: 3))
    }

    private var greeting: LocalizedStringKey {
        switch Calendar.current.component(.hour, from: .now) {
        case 4..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
    }
}

#if DEBUG
#Preview {
    HomeView().modelContainer(DemoData.container)
}
#endif
