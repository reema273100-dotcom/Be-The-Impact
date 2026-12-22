import SwiftData
import SwiftUI

struct HomeView: View {
    @Query private var sessions: [PracticeSession]
    @AppStorage(SettingKey.kata) private var kataID = Kata.all[0].id
    @AppStorage(SettingKey.warmUp) private var warmUp = true
    // Redraws on return to the app, so the greeting and week stay current.
    @Environment(\.scenePhase) private var scenePhase
    @State private var practice: PracticeRequest?

    private var kata: Kata { .with(id: kataID) }

    var body: some View {
        let _ = scenePhase
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    ScreenTitle(greeting)
                    kataCard
                    WeekCard(stats: PracticeStats(sessions: sessions))
                }
                .padding(.horizontal, 20)
                .padding(.top, 32)
                .padding(.bottom, 24)
            }
            .background(Color.night)
            .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(item: $practice) { PracticeView(request: $0) }
    }

    private var kataCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            NavigationLink {
                ChoosePracticeView { practice = $0 }
            } label: {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(kata.name).font(.title.weight(.heavy)).foregroundStyle(.white)
                        Spacer()
                        Image(systemName: "chevron.forward")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Color.mutedText)
                    }
                    Text("\(kata.moves) moves · \(kata.minutes) min")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.chip, in: .rect(cornerRadius: 10))
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel("\(kata.name), \(kata.moves) moves, \(kata.minutes) minutes")
            .accessibilityHint("Choose a different kata")

            Button {
                practice = PracticeRequest(kata: kata, warmUp: warmUp)
            } label: {
                Label("Start Practice", systemImage: "play.fill").font(.title3.bold())
            }
            .buttonStyle(FilledButtonStyle())

            Toggle("Warm up", isOn: $warmUp)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.9))
                .tint(.signal)
        }
        .padding(18)
        .background(Color.card, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.chip))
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
    HomeView().modelContainer(DemoData.container).preferredColorScheme(.dark)
}
#endif
