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
            StreakCalendarView().backBar()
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
        VStack(alignment: .leading, spacing: 14) {
            Text("Your moves").font(.title2.weight(.black)).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            ForEach(Kata.stances) { stance in
                NavigationLink {
                    StanceFeedbackView(stance: stance).backBar()
                } label: {
                    moveCard(stance, count: stats.count(for: stance))
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// One move: its latest score, time and the next thing to fix.
    private func moveCard(_ stance: Stance, count: Int) -> some View {
        let feedback = StanceFeedbackStore.latest(for: stance, in: sessions)
        let progress = stance.timeProgress(in: sessions)
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                scoreRing(feedback?.score)
                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizedStringKey(stance.name)).font(.title3.weight(.heavy))
                    Text(LocalizedStringKey(stance.plainName)).font(.subheadline).foregroundStyle(Color.mutedText)
                    Text("^[\(count) session](inflect: true)").font(.subheadline.weight(.bold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.forward").font(.title3.weight(.bold))
            }
            if let progress {
                Label(timeProgressText(seconds: progress.seconds, faster: progress.faster),
                      systemImage: "stopwatch.fill")
                    .font(.headline)
            }
            if let fix = feedback?.toFix.first {
                Label(AppText.string("Fix next:") + " " + CoachLines.shown(fix.line, arabic: AppText.language == .arabic),
                      systemImage: "target")
                    .font(.headline)
            } else if feedback != nil {
                Label("Nothing to fix. Great form!", systemImage: "checkmark.circle.fill")
                    .font(.headline)
            } else {
                Text("No coach feedback yet").font(.headline)
            }
        }
        .foregroundStyle(Color.ink)
        .multilineTextAlignment(.leading)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("See feedback"))
    }

    private func scoreRing(_ score: Int?) -> some View {
        ZStack {
            Circle().stroke(Color.chip, lineWidth: 8)
            Circle()
                .trim(from: 0, to: CGFloat(score ?? 0) / 100)
                .stroke((score ?? 0) >= 75 ? Color.holdGreen : (score ?? 0) >= 50 ? Color.orange : Color.red, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(verbatim: score.map { "\($0)%" } ?? "–")
                .font(.headline.weight(.black))
                .minimumScaleFactor(0.6)
        }
        .frame(width: 68, height: 68)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

#if DEBUG
#Preview {
    NavigationStack { ProgressScreen {} }.modelContainer(DemoData.container)
}
#endif
