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
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ScreenTitle("Progress")
                if sessions.isEmpty {
                    emptyState
                } else {
                    WeekCard(stats: stats)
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
            tile(stats.sessions.count, "Sessions")
            tile(stats.totalMinutes, "Minutes")
            tile(stats.streak, "Day streak")
        }
    }

    private func tile(_ value: Int, _ label: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value, format: .number)
                .font(.largeTitle.weight(.heavy))
                .foregroundStyle(Color.signal)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }

    private func byStance(_ stats: PracticeStats) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("By stance")
            VStack(spacing: 0) {
                ForEach(Kata.stances) { stance in
                    if stance != Kata.stances.first { divider }
                    row {
                        Text(stance.name).font(.headline).foregroundStyle(Color.ink)
                    } trailing: {
                        Text("^[\(stats.count(for: stance)) session](inflect: true)")
                    }
                }
            }
            .background(Color.card, in: .rect(cornerRadius: 12))
        }
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Recent practice")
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
            .background(Color.card, in: .rect(cornerRadius: 12))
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

#if DEBUG
#Preview {
    ProgressScreen {}.modelContainer(DemoData.container)
}
#endif
