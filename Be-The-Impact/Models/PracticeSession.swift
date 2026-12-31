import Foundation
import SwiftData

/// One finished stance practice. Stored on this iPhone only, with SwiftData.
@Model
final class PracticeSession {
    var stanceNumber: Int = 1
    var startedAt: Date
    var durationSeconds: Int
    // The coach's report. Empty for practices saved before it existed.
    var score: Int?
    var moveSeconds: Int?
    var wentWell: [String]?
    var toFix: [String]?
    var toFixSteps: [String]?

    init(stanceNumber: Int, startedAt: Date, durationSeconds: Int) {
        self.stanceNumber = stanceNumber
        self.startedAt = startedAt
        self.durationSeconds = durationSeconds
    }

    var stance: Stance { Stance(number: stanceNumber) }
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

    func count(for stance: Stance) -> Int {
        sessions.count { $0.stanceNumber == stance.number }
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
        // The latest try of each move shows a different result: excellent (move 1),
        // needs improvement (move 2) and requires practice (move 3).
        let samples: [(daysAgo: Int, stance: Int, seconds: Int, score: Int, moveSeconds: Int, fixes: [String])] = [
            (0, 1, 260, 95, 38, []),
            (1, 2, 245, 62, 55, ["Your punch is too short. Push your fist further forward.",
                                 "Your right foot is not in front yet."]),
            (2, 1, 320, 80, 53, ["Bend your front left knee a bit more."]),
            (4, 3, 250, 35, 70, ["Raise your arm higher, above your forehead.",
                                 "Keep your back straight.", "This step was skipped."]),
            (7, 1, 275, 58, 66, ["Turn your hips further left."]),
            (8, 2, 240, 85, 44, ["Keep your back straight."]),
        ]
        for sample in samples {
            let date = Calendar.current.date(byAdding: .day, value: -sample.daysAgo, to: .now)!
            let session = PracticeSession(
                stanceNumber: sample.stance, startedAt: date, durationSeconds: sample.seconds
            )
            let good = ["Move 1: back leg", "Move 2: stance", "Move 7: rising block"][sample.stance - 1]
            let step = ["Move 1: front knee", "Move 2: punch", "Move 6: rising block"][sample.stance - 1]
            session.score = sample.score
            session.moveSeconds = sample.moveSeconds
            session.wentWell = sample.score >= 50 ? [good] : []
            session.toFix = sample.fixes
            session.toFixSteps = sample.fixes.map { _ in step }
            container.mainContext.insert(session)
        }
        return container
    }()
}
#endif
