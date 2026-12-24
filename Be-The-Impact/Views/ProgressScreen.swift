import SwiftData
import SwiftUI

struct ProgressScreen: View {
    let goToPractice: () -> Void

    @Query(sort: \PracticeSession.startedAt, order: .reverse) private var sessions: [PracticeSession]
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let _ = scenePhase
        let stats = PracticeStats(sessions: sessions)
        NavigationStack {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ScreenTitle("Progress")
                if sessions.isEmpty {
                    emptyState
                } else {
                    WeekRingCard(stats: stats)
                    dayByDay(stats)
                    totals(stats)
                    byStance(stats)
                    recent
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("No practice yet").font(.title2.bold()).foregroundStyle(Color.ink)
            Text("Finish your first stance and it will show up here.")
                .font(.body)
                .foregroundStyle(Color.mutedText)
            Button("Go to practice", action: goToPractice).buttonStyle(FilledButtonStyle())
        }
        .padding(18)
        .background(Color.card, in: .rect(cornerRadius: 20))
    }

    private func totals(_ stats: PracticeStats) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            tile(stats.sessions.count, "Sessions", systemImage: "figure.martial.arts")
            tile(stats.totalMinutes, "Minutes", systemImage: "clock.fill")
        }
    }

    private func dayByDay(_ stats: PracticeStats) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Day by day").font(.title3.weight(.heavy)).foregroundStyle(Color.ink)
            WeekStrip(stats: stats)
        }
        .padding(18)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Days practised this week")
        .accessibilityValue(stats.week.filter(\.isPractised).map { $0.date.formatted(.dateTime.weekday(.wide)) }.formatted(.list(type: .and)))
    }

    private func tile(_ value: Int, _ label: LocalizedStringKey, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: systemImage)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.onSignal)
                .frame(width: 48, height: 48)
                .background(Color.signal, in: .rect(cornerRadius: 14))
                .accessibilityHidden(true)
                .padding(.bottom, 6)
            Text(value, format: .number)
                .font(.system(size: 44, weight: .black, design: .rounded))
                .foregroundStyle(Color.ink)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }

    private func byStance(_ stats: PracticeStats) -> some View {
        let most = max(1, Kata.stances.map { stats.count(for: $0) }.max() ?? 1)
        return VStack(alignment: .leading, spacing: 18) {
            Text("By stance").font(.title3.weight(.heavy)).foregroundStyle(Color.ink)
            Text("Tap a stance for the coach's feedback")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.mutedText)
                .padding(.top, -10)
            ForEach(Kata.stances) { stance in
                let count = stats.count(for: stance)
                let score = StanceFeedbackStore.latest(for: stance)?.score
                NavigationLink {
                    StanceFeedbackView(stance: stance)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 10) {
                            Text(stance.name).font(.headline).foregroundStyle(Color.ink)
                            if let score {
                                Text("Score \(score)")
                                    .font(.subheadline.weight(.heavy))
                                    .foregroundStyle(Color.onSignal)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.signal, in: .capsule)
                            }
                            Spacer()
                            Text("^[\(count) session](inflect: true)")
                                .font(.headline)
                                .foregroundStyle(count == 0 ? Color.mutedText : Color.ink)
                            Image(systemName: "chevron.forward")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(Color.mutedText)
                                .accessibilityHidden(true)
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
                        .frame(height: 18)
                        .accessibilityHidden(true)
                    }
                    .frame(minHeight: 60)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Shows the coach's feedback")
            }
        }
        .padding(18)
        .background(Color.card, in: .rect(cornerRadius: 24))
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent practice").font(.title3.weight(.heavy)).foregroundStyle(Color.ink)
            LazyVStack(spacing: 0) {
                ForEach(sessions.prefix(10)) { session in
                    if session != sessions.first { divider }
                    row {
                        Text(session.stance.name).font(.headline).foregroundStyle(Color.ink)
                        Text(session.startedAt, format: .dateTime.weekday(.wide).day().month())
                            .font(.subheadline)
                            .foregroundStyle(Color.mutedText)
                    } trailing: {
                        Text(Duration.seconds(session.durationSeconds),
                             format: .units(allowed: [.minutes, .seconds], width: .narrow))
                    }
                }
            }
            .background(Color.card, in: .rect(cornerRadius: 24))
        }
    }

    private var divider: some View {
        Rectangle().fill(Color.hairline).frame(height: 1).padding(.leading, 16)
    }

    private func row(
        @ViewBuilder leading: () -> some View, @ViewBuilder trailing: () -> some View
    ) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout())
        return layout {
            VStack(alignment: .leading, spacing: 3) { leading() }
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing().font(.subheadline).foregroundStyle(Color.mutedText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: 60)
        .accessibilityElement(children: .combine)
    }
}

/// This week's practice as a thick ring, with the streak beside it.
private struct WeekRingCard: View {
    let stats: PracticeStats

    var body: some View {
        let days = stats.week.filter(\.isPractised).count
        VStack(spacing: 18) {
            ring(days)
            words(days)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(Color.heroFill, in: .rect(cornerRadius: 28))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: practised \(days) of 7 days. Streak: \(stats.streak) days.")
    }

    private func ring(_ days: Int) -> some View {
        ZStack {
            Circle().stroke(Color.onHero.opacity(0.15), lineWidth: 22)
            Circle()
                .trim(from: 0, to: CGFloat(days) / 7)
                .stroke(Color.heroButton, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: -4) {
                Text(days, format: .number)
                    .font(.system(size: 54, weight: .black, design: .rounded))
                Text("of 7").font(.headline)
            }
            .foregroundStyle(Color.onHero)
        }
        .frame(width: 170, height: 170)
        .padding(11)
    }

    private func words(_ days: Int) -> some View {
        VStack(spacing: 10) {
            Text("^[\(days) day](inflect: true) practised this week")
                .font(.title2.weight(.black))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Label("Streak: ^[\(stats.streak) day](inflect: true)", systemImage: "flame.fill")
                .font(.headline)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .overlay(Capsule().strokeBorder(Color.onHero, lineWidth: 2))
        }
        .foregroundStyle(Color.onHero)
    }
}

#if DEBUG
#Preview {
    ProgressScreen {}.modelContainer(DemoData.container)
}
#endif
