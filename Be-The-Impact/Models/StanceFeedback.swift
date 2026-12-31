import Foundation

/// What the AI camera coach says about one stance. The camera and the AI
/// are built by a teammate; they fill this in. Until then there is none.
struct StanceFeedback {
    /// 0 to 100: how close the stance was to correct.
    let score: Int
    let date: Date
    /// Short sentences the coach can also speak.
    let wentWell: [String]
    /// What was wrong, with the step it happened in.
    let toFix: [MoveReport.Correction]
    /// How long the move took.
    let seconds: Int
    /// True for made-up example feedback, shown with a "Sample" tag.
    var isSample = false
}

enum StanceFeedbackStore {
    /// The latest feedback for a stance, or nil when the coach hasn't
    /// watched it yet.
    static func latest(for stance: Stance, in sessions: [PracticeSession]) -> StanceFeedback? {
        let watched = sessions.filter { $0.stanceNumber == stance.number && $0.score != nil }
        if let session = watched.max(by: { $0.startedAt < $1.startedAt }), let score = session.score {
            return StanceFeedback(
                score: score,
                date: session.startedAt,
                wentWell: session.wentWell ?? [],
                toFix: zip(session.toFixSteps ?? [], session.toFix ?? []).map {
                    MoveReport.Correction(step: $0, line: $1)
                },
                seconds: session.moveSeconds ?? 0
            )
        }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-sampleFeedback") {
            return sample(for: stance)
        }
        #endif
        return nil
    }

    #if DEBUG
    private static func sample(for stance: Stance) -> StanceFeedback? {
        guard stance.number <= 3 else { return nil }
        return StanceFeedback(
            score: [82, 68, 91][stance.number - 1],
            date: .now,
            wentWell: ["Back straight", "Front knee over the toes"],
            toFix: [.init(step: "Move 1: front knee", line: "Bend your front left knee a bit more.")],
            seconds: 42,
            isSample: true
        )
    }
    #endif
}
