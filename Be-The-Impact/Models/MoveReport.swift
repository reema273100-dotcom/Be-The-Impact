import Foundation

/// What the coach noticed during one move: how long it took, which steps were
/// done cleanly and what had to be corrected.
struct MoveReport {
    struct Correction {
        let step: String
        let line: String
    }

    private var startedAt: Date?
    private var endedAt: Date?
    private var pausedAt: Date?
    private var pausedSeconds: TimeInterval = 0
    private var passed: [(stage: StanceStage, skipped: Bool)] = []
    private var mistakes: [(stage: StanceStage, line: String)] = []

    mutating func start() { startedAt = Date() }
    mutating func pause() { pausedAt = Date() }

    mutating func resume() {
        if let pausedAt, startedAt != nil { pausedSeconds += Date().timeIntervalSince(pausedAt) }
        pausedAt = nil
    }

    mutating func finish() { endedAt = Date() }

    /// Counts each correction once per step, however often the coach repeats it.
    mutating func correct(_ line: String, at stage: StanceStage) {
        guard !mistakes.contains(where: { $0.stage == stage && $0.line == line }) else { return }
        mistakes.append((stage, line))
    }

    mutating func pass(_ stage: StanceStage, skipped: Bool) {
        passed.append((stage, skipped))
    }

    /// Time spent doing the move, without pauses or placing the phone.
    var seconds: Int {
        guard let startedAt else { return 0 }
        return max(0, Int((endedAt ?? pausedAt ?? Date()).timeIntervalSince(startedAt) - pausedSeconds))
    }

    /// 0 to 100. A clean step is worth 100, each different correction takes off 15
    /// (never below 40), and a skipped step is worth 0.
    var score: Int {
        guard !passed.isEmpty else { return 0 }
        let points = passed.map { step in
            step.skipped ? 0 : max(40, 100 - 15 * mistakes.filter { $0.stage == step.stage }.count)
        }
        return points.reduce(0, +) / points.count
    }

    /// The score a move needs before the next one opens.
    static let passingScore = 75

    /// Good enough to move on: a high enough score and no skipped step.
    var isPassed: Bool { score >= Self.passingScore && !passed.contains(where: \.skipped) }

    var wentWell: [String] {
        passed.filter { step in !step.skipped && !mistakes.contains { $0.stage == step.stage } }
            .compactMap { $0.stage.stepName }
    }

    var corrections: [Correction] {
        mistakes.map { Correction(step: $0.stage.stepName ?? "", line: $0.line) }
            + passed.filter(\.skipped).map { Correction(step: $0.stage.stepName ?? "", line: "This step was skipped.") }
    }
}

extension StanceStage {
    /// A short name for the feedback screen.
    var stepName: String? {
        switch self {
        case .move1Step: "Move 1: turn and step"
        case .move1Knee: "Move 1: front knee"
        case .move1BackLeg: "Move 1: back leg"
        case .move1DownBlock: "Move 1: downward block"
        case .move2Step: "Move 2: step forward"
        case .move2KneeAndBackLeg: "Move 2: stance"
        case .move2PunchAndHold: "Move 2: punch"
        case .move3TurnAndStep: "Move 3: turn around"
        case .move3StanceAndBlock: "Move 3: stance and block"
        case .move4StepForward: "Move 4: step forward"
        case .move4StanceAndPunch: "Move 4: stance and punch"
        case .move5TurnAndStep: "Move 5: turn to the front"
        case .move5StanceAndBlock: "Move 5: stance and block"
        case .move6AgeUke: "Move 6: rising block"
        case .move7AgeUke: "Move 7: rising block"
        case .move8AgeUke: "Move 8: rising block"
        default: nil
        }
    }
}

extension PracticeSession {
    /// Done correctly: a high enough score and no skipped step.
    var isPassed: Bool {
        (score ?? 0) >= MoveReport.passingScore && !(toFix ?? []).contains("This step was skipped.")
    }
}

extension Stance {
    /// The first move is always open. Each other move opens once the one before
    /// it has been done correctly at least once.
    func isUnlocked(in sessions: [PracticeSession]) -> Bool {
        number == 1 || sessions.contains { $0.stanceNumber == number - 1 && $0.isPassed }
    }

    /// The time of the latest correct try, and how many seconds faster it was than
    /// the correct try before it (negative: slower). Only correct tries count, so
    /// rushing through a move never looks like progress.
    func timeProgress(in sessions: [PracticeSession]) -> (seconds: Int, faster: Int?)? {
        let times = sessions
            .filter { $0.stanceNumber == number && $0.isPassed }
            .sorted { $0.startedAt > $1.startedAt }
            .compactMap(\.moveSeconds)
        guard let latest = times.first else { return nil }
        return (latest, times.count > 1 ? times[1] - latest : nil)
    }
}

/// "Time: 0:42", and how it compares with the try before.
func timeProgressText(seconds: Int, faster: Int?) -> String {
    let time = Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond))
    var text = AppText.format("Last correct time: %@", time)
    if let faster {
        let change = faster > 0 ? AppText.format("%lld seconds faster than before", faster)
            : faster < 0 ? AppText.format("%lld seconds slower than before", -faster)
            : AppText.string("Same time as before")
        text += "\n" + change
    }
    return text
}
