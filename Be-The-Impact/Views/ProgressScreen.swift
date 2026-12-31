import SwiftData
import SwiftUI

struct ProgressScreen: View {
    let goToPractice: () -> Void

    @Query(sort: \PracticeSession.startedAt, order: .reverse) private var sessions: [PracticeSession]
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let _ = scenePhase
        let stats = PracticeStats(sessions: sessions)
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ScreenTitle("Progress")
                if sessions.isEmpty {
                    emptyState
                } else {
                    totalCard
                    calendarLink
                    byMove(stats)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("No practice yet").font(.title2.bold()).foregroundStyle(Color.ink)
            Text("Finish your first move and your sessions will show here.")
                .font(.title3)
                .foregroundStyle(Color.ink)
            Button("Start your first move", action: goToPractice).buttonStyle(FilledButtonStyle())
        }
        .padding(18)
        .background(Color.card, in: .rect(cornerRadius: 20))
    }

    private var totalCard: some View {
        HStack(spacing: 18) {
            Text(sessions.count, format: .number)
                .font(.system(size: 60, weight: .black, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text("Total practiced sessions")
                .font(.title3.weight(.heavy))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color.onHero)
        .padding(.horizontal, 22)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.heroFill, in: .rect(cornerRadius: 28))
        .accessibilityElement(children: .combine)
    }

    private var calendarLink: some View {
        NavigationLink {
            StreakCalendarView()
        } label: {
            HStack(spacing: 16) {
                Image(systemName: "calendar")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.onSignal)
                    .frame(width: 52, height: 52)
                    .background(Color.signal, in: .rect(cornerRadius: 14))
                    .accessibilityHidden(true)
                Text("Streak calendar")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.forward")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.ink)
                    .accessibilityHidden(true)
            }
            .padding(16)
            .frame(minHeight: 84)
            .background(Color.card, in: .rect(cornerRadius: 24))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func byMove(_ stats: PracticeStats) -> some View {
        let most = max(1, Kata.stances.map { stats.count(for: $0) }.max() ?? 1)
        return VStack(alignment: .leading, spacing: 18) {
            Text("Sessions for each move").font(.title3.weight(.heavy)).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            ForEach(Kata.stances) { stance in
                let count = stats.count(for: stance)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(LocalizedStringKey(stance.name)).font(.headline).foregroundStyle(Color.ink)
                            Text(LocalizedStringKey(stance.plainName)).font(.subheadline).foregroundStyle(Color.mutedText)
                        }
                        Spacer()
                        Text("^[\(count) session](inflect: true)").font(.headline).foregroundStyle(Color.ink)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.chip)
                            if count > 0 {
                                Capsule().fill(Color.accent)
                                    .frame(width: max(20, proxy.size.width * CGFloat(count) / CGFloat(most)))
                            }
                        }
                    }
                    .frame(height: 16)
                    .accessibilityHidden(true)
                    if let progress = stance.timeProgress(in: sessions) {
                        Label(timeProgressText(seconds: progress.seconds, faster: progress.faster),
                              systemImage: "stopwatch.fill")
                            .font(.headline)
                            .foregroundStyle(Color.ink)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(18)
        .background(Color.card, in: .rect(cornerRadius: 24))
    }
}

#if DEBUG
#Preview {
    ProgressScreen {}.modelContainer(DemoData.container)
}
#endif
