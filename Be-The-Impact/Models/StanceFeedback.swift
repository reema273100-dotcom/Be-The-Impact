import Foundation

/// What the AI camera coach says about one stance. The camera and the AI
/// are built by a teammate; they fill this in. Until then there is none.
struct StanceFeedback {
    /// 0 to 100: how close the stance was to correct.
    let score: Int
    let date: Date
    /// Short sentences the coach can also speak.
    let wentWell: [String]
    /// The one thing to fix next.
    let fixNext: String
    /// True for made-up example feedback, shown with a "Sample" tag.
    var isSample = false
}

enum StanceFeedbackStore {
    /// The latest feedback for a stance, or nil when the coach hasn't
    /// watched it yet. Hook the AI camera's results in here.
    static func latest(for stance: Stance) -> StanceFeedback? {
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
            fixNext: "Turn your back foot out a little more",
            isSample: true
        )
    }
    #endif
}
