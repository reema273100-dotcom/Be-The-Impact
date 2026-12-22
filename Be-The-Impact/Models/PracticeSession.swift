import Foundation
import SwiftData

/// One finished practice. Stored on this iPhone only, with SwiftData.
@Model
final class PracticeSession {
    var kataID: String
    var startedAt: Date
    var durationSeconds: Int
    var warmedUp: Bool

    init(kataID: String, startedAt: Date, durationSeconds: Int, warmedUp: Bool) {
        self.kataID = kataID
        self.startedAt = startedAt
        self.durationSeconds = durationSeconds
        self.warmedUp = warmedUp
    }

    var kata: Kata { .with(id: kataID) }
}

/// Numbers shown on Home and Progress, worked out from the saved sessions.
struct PracticeStats {
    struct Day: Identifiable {
        let date: Date
        let isPractised: Bool
        let isToday: Bool
        var id: Date { date }
    }

    let sessions: [PracticeSession]
    var now = Date()
    var calendar = Calendar.current

    private var practisedDays: Set<Date> {
        Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
    }

    var week: [Day] {
        guard let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start else { return [] }
        let practised = practisedDays
        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            return Day(
                date: date,
                isPractised: practised.contains(calendar.startOfDay(for: date)),
                isToday: calendar.isDate(date, inSameDayAs: now)
            )
        }
    }

    var totalMinutes: Int {
        Int((Double(sessions.reduce(0) { $0 + $1.durationSeconds }) / 60).rounded())
    }

    /// Days in a row up to today. Yesterday still counts, so the streak
    /// isn't lost before today's practice.
    var streak: Int {
        let practised = practisedDays
        var day = calendar.startOfDay(for: now)
        if !practised.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var count = 0
        while practised.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    func count(for kata: Kata) -> Int {
        sessions.count { $0.kataID == kata.id }
    }
}

#if DEBUG
/// Sample sessions for previews and for running with the `-demoData` launch
/// argument. Kept in memory, so they never mix with real practice.
enum DemoData {
    static let isRequested = ProcessInfo.processInfo.arguments.contains("-demoData")

    static let container: ModelContainer = {
        let container = try! ModelContainer(
            for: PracticeSession.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let samples: [(daysAgo: Int, kata: Int, seconds: Int)] = [
            (0, 0, 260), (1, 0, 245), (2, 1, 320), (4, 0, 250), (7, 2, 275), (8, 0, 240),
        ]
        for sample in samples {
            let date = Calendar.current.date(byAdding: .day, value: -sample.daysAgo, to: .now)!
            container.mainContext.insert(PracticeSession(
                kataID: Kata.all[sample.kata].id, startedAt: date,
                durationSeconds: sample.seconds, warmedUp: sample.daysAgo.isMultiple(of: 2)
            ))
        }
        return container
    }()
}
#endif
