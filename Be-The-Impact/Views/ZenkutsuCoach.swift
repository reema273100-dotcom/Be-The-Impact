import os
import Foundation
import Combine
import CoreGraphics
import AVFoundation
import AudioToolbox
import UIKit
import MediaPipeTasksVision

enum StanceStage: Int, CaseIterable {
    case findBody = 0
    // Move 1: Left Zenkutsu-dachi + Left Gedan-barai (Downward Block)
    case move1Step = 1
    case move1Knee = 2
    case move1BackLeg = 3
    case move1DownBlock = 4
    // Move 2: Right Zenkutsu-dachi + Right Chudan Oi-zuki (Lunge Punch)
    case move2Step = 5
    case move2KneeAndBackLeg = 6
    case move2PunchAndHold = 7
    // Move 3: Turn 180° Right -> Right Zenkutsu-dachi + Right Gedan-barai (Downward Block)
    case move3TurnAndStep = 8
    case move3StanceAndBlock = 9
    // Move 4: Stay Facing Right -> Step Left Forward -> Left Zenkutsu-dachi + Left Chudan Oi-zuki (Lunge Punch)
    case move4StepForward = 10
    case move4StanceAndPunch = 11
    // Move 5: Turn 90° Left (Face Front/Camera) -> Left Zenkutsu-dachi + Left Gedan-barai (Downward Block)
    case move5TurnAndStep = 12
    case move5StanceAndBlock = 13
    // Move 6: Step Right Forward -> Right Zenkutsu-dachi + Right Age-uke (Rising Block)
    case move6AgeUke = 14
    // Move 7: Step Left Forward -> Left Zenkutsu-dachi + Left Age-uke (Rising Block)
    case move7AgeUke = 15
    // Move 8: Step Right Forward -> Right Zenkutsu-dachi + Right Age-uke (Rising Block)
    case move8AgeUke = 16
    // Full Combo: Perform Moves 1 -> 5 together in sequence
    case comboResetYoi = 17
    case comboMove1 = 18
    case comboMove2 = 19
    case comboMove3 = 20
    case comboMove4 = 21
    case comboMove5 = 22
    case completed = 23

    /// Which kata move (1–8) a step belongs to, or nil for Yoi, the combo and the end.
    var moveNumber: Int? {
        let t = title
        guard t.hasPrefix("MOVE "), let n = Int(t.dropFirst(5).prefix { $0.isNumber }) else { return nil }
        return n
    }

    var title: String {
        switch self {
        case .findBody: return "READY POSITION (YOI)"
        case .move1Step: return "MOVE 1 (1/4): ZENKUTSU-DACHI LEFT"
        case .move1Knee: return "MOVE 1 (2/4): BEND FRONT KNEE"
        case .move1BackLeg: return "MOVE 1 (3/4): LOCK BACK LEG"
        case .move1DownBlock: return "MOVE 1 (4/4): GEDAN-BARAI (LEFT)"
        case .move2Step: return "MOVE 2 (1/3): STEP RIGHT FORWARD"
        case .move2KneeAndBackLeg: return "MOVE 2 (2/3): ZENKUTSU-DACHI RIGHT"
        case .move2PunchAndHold: return "MOVE 2 (3/3): CHUDAN OI-ZUKI (RIGHT)"
        case .move3TurnAndStep: return "MOVE 3 (1/2): TURN 180° RIGHT"
        case .move3StanceAndBlock: return "MOVE 3 (2/2): GEDAN-BARAI (RIGHT)"
        case .move4StepForward: return "MOVE 4 (1/2): STEP LEFT FORWARD"
        case .move4StanceAndPunch: return "MOVE 4 (2/2): CHUDAN OI-ZUKI (LEFT)"
        case .move5TurnAndStep: return "MOVE 5 (1/2): TURN 90° LEFT (FRONT)"
        case .move5StanceAndBlock: return "MOVE 5 (2/2): GEDAN-BARAI (LEFT)"
        case .move6AgeUke: return "MOVE 6: AGE-UKE (RIGHT)"
        case .move7AgeUke: return "MOVE 7: AGE-UKE (LEFT)"
        case .move8AgeUke: return "MOVE 8: AGE-UKE (RIGHT)"
        case .comboResetYoi: return "COMBO (1/6): RETURN TO YOI"
        case .comboMove1: return "COMBO (2/6): GEDAN-BARAI LEFT"
        case .comboMove2: return "COMBO (3/6): OI-ZUKI RIGHT"
        case .comboMove3: return "COMBO (4/6): GEDAN-BARAI RIGHT"
        case .comboMove4: return "COMBO (5/6): OI-ZUKI LEFT"
        case .comboMove5: return "COMBO (6/6): GEDAN-BARAI LEFT"
        case .completed: return "HEIAN SHODAN MOVES 1–8 COMPLETE"
        }
    }
}

final class ZenkutsuCoach: NSObject, ObservableObject, AVSpeechSynthesizerDelegate, AVAudioPlayerDelegate, @unchecked Sendable {
    @Published var statusText: String = "Face the camera in Yoi and step back until your full body is visible."
    @Published var stageTitle: String = StanceStage.findBody.title
    @Published var frontKneeAngle: Double = 0
    @Published var backKneeAngle: Double = 0
    @Published var isStanceValid: Bool = false
    @Published var holdProgress: Double = 0.0

    // Stage-aware badge labels & green indicators
    @Published var leftKneeTitle: String = "Left Knee"
    @Published var rightKneeTitle: String = "Right Knee"
    @Published var leftTargetHint: String = "Target > 138°"
    @Published var rightTargetHint: String = "Target > 138°"
    @Published var bodyPoints: [CGPoint] = []
    @Published var bufferSize: CGSize = CGSize(width: 480, height: 640)
    @Published var frontKneeGood: Bool = false
    @Published var backKneeGood: Bool = false

    /// True while the coach helps the user get their whole body in the picture.
    @Published private(set) var isPlacingPhone = false
    @Published private(set) var isPaused = false

    private let synthesizer = AVSpeechSynthesizer()
    private let hapticGenerator = UINotificationFeedbackGenerator()
    private(set) var isCurrentlySpeaking: Bool = false
    /// Plays Yara's Arabic recordings (Coach Audio folder) in place of the iPhone voice.
    private var clipPlayer: AVAudioPlayer?

    // 4-frame smoothing for responsive, lag-free updates
    private var leftKneeHistory: [Double] = []
    private var rightKneeHistory: [Double] = []
    private var leftElbowHistory: [Double] = []
    private var rightElbowHistory: [Double] = []
    private var torsoHistory: [Double] = []
    private var rightTorsoHistory: [Double] = []
    private var strideRatioHistory: [Double] = []
    private let windowSize = 4

    // Responsive motion detection
    private var prevLeftKnee: Double?
    private var prevRightKnee: Double?
    private var prevStrideRatio: Double?
    private var settledStartTime: Date?
    private let settleDelaySeconds: TimeInterval = 0.25

    // State machine & hold timers
    private(set) var currentStage: StanceStage = .findBody
    private var stageEnteredTime: Date = Date()
    private var stageSuccessStartTime: Date? = nil
    private let briefMoveWindowSeconds: TimeInterval = 0.50
    private let requiredHoldSeconds: TimeInterval = 1.2
    private let finalHoldSeconds: TimeInterval = 1.6

    // Event-driven speech tracking
    private var lastSpokenCue: String = ""
    private var lastSpokenTime: Date = .distantPast

    private enum LandmarkIndex {
        static let nose = 0
        static let leftEar = 7
        static let rightEar = 8
        static let leftShoulder = 11
        static let rightShoulder = 12
        static let leftElbow = 13
        static let rightElbow = 14
        static let leftWrist = 15
        static let rightWrist = 16
        static let leftHip = 23
        static let rightHip = 24
        static let leftKnee = 25
        static let rightKnee = 26
        static let leftAnkle = 27
        static let rightAnkle = 28
    }

    override init() {
        super.init()
        synthesizer.delegate = self
        // When the microphone starts, iOS switches the audio route and can silently drop
        // the line being spoken. Say that line again instead of losing it.
        NotificationCenter.default.addObserver(forName: AVAudioSession.routeChangeNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self?.resumeIfCutOff() }
        }
        // VoiceOver reads an item each time the user moves to it. The coach waits meanwhile.
        NotificationCenter.default.addObserver(forName: UIAccessibility.elementFocusedNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            DispatchQueue.main.async { self?.letVoiceOverSpeak() }
        }
    }

    // MARK: - Taking turns with VoiceOver
    /// How long VoiceOver gets to read an item before the coach goes on.
    private let voiceOverTurnSeconds: TimeInterval = 2
    private var quietUntil = Date.distantPast
    private var quietCheck: DispatchWorkItem?
    /// True from the start of a practice until its screen closes.
    private var isPractising = false

    /// Main thread only. Stops the coach's line, keeps it to say again, and waits.
    private func letVoiceOverSpeak() {
        guard isPractising, !isPaused, UIAccessibility.isVoiceOverRunning else { return }
        quietUntil = Date().addingTimeInterval(voiceOverTurnSeconds)
        if isCurrentlySpeaking, let item = currentItem {
            let waiting = voiceQueue
            silenceNow()
            voiceQueue = [item] + waiting
        }
        playNext()
    }

    /// Main thread only. True if VoiceOver has its turn now; the coach carries on after it.
    private func isWaitingForVoiceOver() -> Bool {
        let wait = quietUntil.timeIntervalSinceNow
        guard wait > 0, UIAccessibility.isVoiceOverRunning else { return false }
        quietCheck?.cancel()
        let check = DispatchWorkItem { [weak self] in
            guard let self, !self.isCurrentlySpeaking else { return }
            self.playNext()
        }
        quietCheck = check
        DispatchQueue.main.asyncAfter(deadline: .now() + wait + 0.05, execute: check)
        return true
    }

    // MARK: - Pause
    /// Main thread. The Pause button and the two-finger double tap use this.
    func togglePause() {
        if isPaused {
            resume()
            repeatRequested()
        } else {
            guard currentStage != .completed else { return }
            isPaused = true
            silenceNow()
            stageSuccessStartTime = nil
            settledStartTime = nil
            placedSince = nil
            holdProgress = 0
        }
    }

    /// Goes on without repeating the last line, for when another line follows.
    private func resume() {
        guard isPaused else { return }
        isPaused = false
        lastPoseAt = Date()
        stageEnteredTime = Date()
        recentTips.removeAll()
    }

    // MARK: - Placing the phone
    private static let stepBackLine = "Step back until your whole body is in view."
    private static let moveRightLine = "Move a little to your right."
    private static let moveLeftLine = "Move a little to your left."
    private static let placedLine = "I can see all of you. Get ready."

    var isCameraRunning = false
    private var isPlacing = false
    private var placedSince: Date?
    private var lastPoseAt = Date.distantPast
    private var nobodyTimer: Timer?
    /// The move's first instruction, said once the user is in the picture.
    private var firstInstruction: String?

    /// What to change so the whole body is in the picture, or nil when it already is.
    /// The limits are a starting guess: check them with real users.
    private func placementLine(for landmarks: [NormalizedLandmark]) -> String? {
        func isInPicture(_ index: Int) -> Bool {
            let point = landmarks[index]
            return (point.visibility ?? 0) >= 0.20 && point.y > 0.02 && point.y < 0.99
        }
        guard landmarks.count >= 33,
              isInPicture(LandmarkIndex.nose),
              isInPicture(LandmarkIndex.leftAnkle),
              isInPicture(LandmarkIndex.rightAnkle) else { return Self.stepBackLine }

        // The camera picture is not mirrored here: the user's own right is towards x = 0.
        let middle = (landmarks[LandmarkIndex.leftHip].x + landmarks[LandmarkIndex.rightHip].x) / 2
        if middle > 0.70 { return Self.moveRightLine }
        if middle < 0.30 { return Self.moveLeftLine }
        return nil
    }

    private func checkPlacement(_ landmarks: [NormalizedLandmark], bufferSize: CGSize) {
        let points = landmarks.map { CGPoint(x: CGFloat($0.x), y: CGFloat($0.y)) }
        let line = placementLine(for: landmarks)
        let shown = line ?? Self.placedLine
        DispatchQueue.main.async {
            self.bufferSize = bufferSize
            self.bodyPoints = points
            if self.isPlacing, self.statusText != shown { self.statusText = shown }
        }
        if let line {
            placedSince = nil
            speakIfChanged(line)
            return
        }
        guard let since = placedSince else {
            placedSince = Date()
            return
        }
        if Date().timeIntervalSince(since) >= 1 { finishPlacing() }
    }

    /// The whole body is in the picture (or the user said "next"): start the move.
    private func finishPlacing() {
        guard isPlacing else { return }
        isPlacing = false
        placedSince = nil
        stageEnteredTime = Date()
        stageSuccessStartTime = nil
        settledStartTime = nil
        let instruction = firstInstruction
        // The nobody timer keeps running during the move too, so the coach also says
        // "I can't see you" if the user walks out of the picture mid-move.
        DispatchQueue.main.async {
            self.isPlacingPhone = false
            if let instruction { self.statusText = instruction }
        }
        speak(Self.placedLine, interrupt: true)
        if let instruction { speak(instruction, interrupt: false) }
        lastInstruction = instruction ?? entryCue(for: currentStage)
    }

    /// The camera reports nothing at all when it sees nobody, so a timer notices that.
    private func watchForNobody() {
        nobodyTimer?.invalidate()
        lastPoseAt = Date()
        nobodyTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            DispatchQueue.main.async { self?.remindIfNobodyIsSeen() }
        }
    }

    private func remindIfNobodyIsSeen() {
        guard !isPaused, isCameraRunning, currentStage != .completed,
              Date().timeIntervalSince(lastPoseAt) > (isPlacing ? 3 : 4) else { return }
        placedSince = nil
        bodyPoints = []
        if !isPlacing, framingProblemSince == nil { framingProblemSince = Date() }
        statusText = Self.cueNoBody
        speakIfChanged(Self.cueNoBody)
    }

    /// Main thread. Call when the practice screen closes.
    func endPractice() {
        isPractising = false
        isPlacing = false
        isPlacingPhone = false
        isPaused = false
        isCameraRunning = false
        nobodyTimer?.invalidate()
        nobodyTimer = nil
        quietCheck?.cancel()
        quietCheck = nil
        stopSpeaking()
    }

    // MARK: - Steps, for the screen
    var stepNumber: Int { (plan.firstIndex(of: currentStage) ?? 0) + 1 }
    var stepCount: Int { max(plan.count, 1) }
    /// False when every step was skipped with "next", so nothing was really practised.
    private(set) var passedAStep = false
    private var isSkipping = false

    private var currentItem: VoiceItem?

    // MARK: - Framing (head to toe in view)
    static let cueNoBody = "I can't see you. Stand the phone up and step back three steps."
    static let cueHead = "Your head is out of view. Step back a little."
    static let cueStepRight = "Take a step to your right."
    static let cueStepLeft = "Take a step to your left."
    static let cueBodyInView = "I can see all of you now."
    static let cueNextMove = "That move is done. Get ready for the new one."
    private var framingProblemSince: Date?
    private var lastBodyConfirm = Date.distantPast
    private var noBodySince: Date?

    /// What is wrong with the framing, if anything. Left and right come from the user's
    /// own shoulders, so it is right whether or not the camera image is mirrored.
    private func framingCue(_ lm: [NormalizedLandmark]) -> String? {
        let nose = lm[LandmarkIndex.nose]
        let eyesVisible = [1, 2, 4, 5].map { lm[$0] }.contains { ($0.visibility ?? 0) >= 0.3 && $0.y > 0.01 }
        if (nose.visibility ?? 0) < 0.3 || nose.y < 0.02 || !eyesVisible { return Self.cueHead }
        let lHip = lm[LandmarkIndex.leftHip], rHip = lm[LandmarkIndex.rightHip]
        let lSh = lm[LandmarkIndex.leftShoulder], rSh = lm[LandmarkIndex.rightShoulder]
        let centerX = Double(lHip.x + rHip.x + lSh.x + rSh.x) / 4
        let offset = centerX - 0.5
        guard abs(offset) > 0.28 else { return nil }
        // Image direction of the user's own left side.
        let userLeftSign = Double(lSh.x - rSh.x + lHip.x - rHip.x)
        guard abs(userLeftSign) > 0.02 else { return nil }  // side-on: can't tell, say nothing
        // Off towards their own left -> step to their right, and the other way round.
        return (offset > 0) == (userLeftSign > 0) ? Self.cueStepRight : Self.cueStepLeft
    }

    /// True while the coach itself is saying the command words ("you can say: help,
    /// repeat..."), so the microphone doesn't take the coach's own voice as a command.
    var isSayingCommandWords: Bool {
        guard isCurrentlySpeaking, let item = currentItem else { return false }
        let hintIDs = ["commands", "not_caught"]
        switch item {
        case .clip(let url): return hintIDs.contains { url.lastPathComponent.contains($0) }
        case .speech(let text):
            return hintIDs.contains { id in CoachLines.byID[id].map { [$0.ar, $0.en].contains(text) } ?? false }
        }
    }
    private var replayedItem: VoiceItem?

    private func resumeIfCutOff() {
        guard isCurrentlySpeaking, let item = currentItem else { return }
        let stillPlaying: Bool
        switch item {
        case .clip: stillPlaying = clipPlayer?.isPlaying ?? false
        case .speech: stillPlaying = synthesizer.isSpeaking
        }
        guard !stillPlaying, replayedItem != item else { return }
        replayedItem = item
        CoachLog.audio.error("A line was cut off by an audio change; saying it again")
        currentUtterance = nil
        watchdog?.cancel()
        voiceQueue.insert(item, at: 0)
        isCurrentlySpeaking = false
        playNext()
    }

    // MARK: - AVSpeechSynthesizerDelegate
    // Callbacks for a line that was already cut off or replaced are ignored, so a late
    // "cancelled" can never mark the coach silent while a newer line plays.
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        isCurrentlySpeaking = true
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        if let current = currentUtterance, current !== utterance { return }
        currentUtterance = nil
        itemFinished()
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        guard player === clipPlayer else { return }
        itemFinished()
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        CoachLog.audio.error("Recording failed to play: \(String(describing: error), privacy: .public)")
        guard player === clipPlayer else { return }
        itemFinished()
    }

    /// The line playing now ended (or never started): go on to the next one.
    private func itemFinished() {
        currentItem = nil
        watchdog?.cancel()
        watchdog = nil
        isCurrentlySpeaking = false
        playNext()
    }

    /// Silences the coach, for example when the practice screen closes.
    func stopSpeaking() {
        DispatchQueue.main.async {
            self.synthesizer.stopSpeaking(at: .immediate)
            self.clipPlayer?.stop()
            self.clipPlayer = nil
            self.isCurrentlySpeaking = false
            self.voiceQueue.removeAll()
            self.currentItem = nil
            self.currentUtterance = nil
            self.watchdog?.cancel()
            self.watchdog = nil
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        if let current = currentUtterance, current !== utterance { return }
        currentUtterance = nil
        isCurrentlySpeaking = false
    }

    func resetLesson() {
        plan = []
        planName = ""
        pendingPlanCue = nil
        currentStage = .findBody
        stageEnteredTime = Date()
        stageSuccessStartTime = nil
        settledStartTime = nil
        prevLeftKnee = nil
        prevRightKnee = nil
        prevStrideRatio = nil
        leftKneeHistory.removeAll()
        rightKneeHistory.removeAll()
        leftElbowHistory.removeAll()
        rightElbowHistory.removeAll()
        torsoHistory.removeAll()
        rightTorsoHistory.removeAll()
        strideRatioHistory.removeAll()
        lastSpokenCue = ""
        lastSpokenTime = .distantPast

        let resetCue = "Starting over. Face the camera in Yoi."
        DispatchQueue.main.async {
            self.stageTitle = StanceStage.findBody.title
            self.statusText = resetCue
            self.isStanceValid = false
            self.holdProgress = 0
            self.frontKneeGood = false
            self.backKneeGood = false
            self.leftKneeTitle = "Left Knee"
            self.rightKneeTitle = "Right Knee"
            self.leftTargetHint = "Target > 138°"
            self.rightTargetHint = "Target > 138°"
        }
        speak(resetCue, interrupt: true)
    }

    // MARK: - One move button = one technique
    // Each move button in the app practises only its own technique, then finishes:
    // 1 Gedan-barai = moves 1, 3, 5; 2 Chudan Oi-zuki = moves 2, 4; 3 Age-uke = moves 6, 7, 8.
    // The lesson always begins in Yoi (findBody); no plan = the whole lesson, as before.
    private var plan: [StanceStage] = []
    private var planName = ""
    private var pendingPlanCue: String?

    private static func plan(for stanceNumber: Int) -> (name: String, stages: [StanceStage])? {
        switch stanceNumber {
        case 1: return ("Gedan-barai", [.move1Step, .move1Knee, .move1BackLeg, .move1DownBlock,
                                        .move3TurnAndStep, .move3StanceAndBlock,
                                        .move5TurnAndStep, .move5StanceAndBlock])
        case 2: return ("Chudan Oi-zuki", [.move2Step, .move2KneeAndBackLeg, .move2PunchAndHold,
                                           .move4StepForward, .move4StanceAndPunch])
        case 3: return ("Age-uke", [.move6AgeUke, .move7AgeUke, .move8AgeUke])
        default: return nil
        }
    }

    /// What the coach says when a button jumps to a move that does not follow the one before it.
    private func entryCue(for stage: StanceStage) -> String {
        switch stage {
        case .move1Step: return "Move 1. Turn left into Zenkutsu-dachi, left front stance, and prepare your left foot forward."
        case .move2Step: return "Move 2. Turn to face left and step your right foot forward into Zenkutsu-dachi."
        case .move3TurnAndStep: return "Move 3. Turn 180 degrees to your right into Zenkutsu-dachi with your right foot forward."
        case .move4StepForward: return "Move 4. Turn to face right and step your left foot forward into Zenkutsu-dachi."
        case .move5TurnAndStep: return "Move 5. Turn 90 degrees left to face forward into Zenkutsu-dachi with your left foot forward."
        case .move6AgeUke: return "Move 6. Step right forward into Zenkutsu-dachi with right Age-uke rising block."
        default: return Self.stageInstructions[stage] ?? stage.title.capitalized
        }
    }

    /// The instruction Shaden's coach gives when each step begins (her own words).
    private static let stageInstructions: [StanceStage: String] = [
        .findBody: "Stand straight in Yoi facing the camera.",
        .move1Knee: "Now bend your front left knee forward.",
        .move1BackLeg: "Now straighten your back right leg.",
        .move1DownBlock: "Gedan-barai! Left downward block. Angle your left arm down at 45 degrees and pull your right hikite to your hip.",
        .move2KneeAndBackLeg: "Bend your front right knee and lock your back left leg.",
        .move2PunchAndHold: "Chudan Oi-zuki! Right lunge punch straight forward at chest height, left hikite to your hip.",
        .move3StanceAndBlock: "Gedan-barai! Right downward block. Bend your front right knee and lock your back left leg.",
        .move4StanceAndPunch: "Chudan Oi-zuki! Left lunge punch straight forward at chest height, right hikite to your hip.",
        .move5StanceAndBlock: "Gedan-barai! Left downward block. Bend your front left knee and lock your back right leg.",
        .move7AgeUke: "Move 7. Step left forward with left Age-uke rising block.",
        .move8AgeUke: "Move 8. Step right forward with right Age-uke rising block.",
    ]

    // MARK: - Voice commands (from VoiceCommandListener)
    /// The last step instruction given, for "repeat".
    private var lastInstruction = ""

    private var appLanguage: CoachLanguage {
        AppText.language
    }

    /// Main thread. Silences whatever is playing and says the coach line `english` now.
    private func answer(_ english: String) {
        silenceNow()
        lastSpokenCue = english
        lastSpokenTime = Date()
        voiceItems(for: english).forEach(enqueue)
    }

    /// "I don't know how to do this": the step's instruction, then what the camera
    /// sees needs fixing right now (the coach's current tip), if it is different.
    func helpRequested() {
        resume()
        if isPlacing { return answer(statusText) }
        let instruction = currentStage == .completed ? planDoneMessage : entryCue(for: currentStage)
        answer(instruction)
        let now = statusText
        if now != instruction, !now.isEmpty,
           CoachLines.ids(for: now) != CoachLines.ids(for: instruction) {
            voiceItems(for: now).forEach(enqueue)
        }
    }

    func repeatRequested() {
        resume()
        if isPlacing { return answer(statusText) }
        answer(lastInstruction.isEmpty ? entryCue(for: currentStage) : lastInstruction)
    }

    /// "Next": skip to the next step of this move, as if it had been passed.
    func nextRequested() {
        guard currentStage != .completed else { return }
        resume()
        if isPlacing { return finishPlacing() }
        isSkipping = true
        defer { isSkipping = false }
        let all = StanceStage.allCases
        let natural = all.firstIndex(of: currentStage).flatMap { $0 + 1 < all.count ? all[$0 + 1] : nil } ?? .completed
        pendingPlanCue = nil
        transitionTo(natural)
        pendingPlanCue = nil
        answer(currentStage == .completed ? planDoneMessage : entryCue(for: currentStage))
        let title = currentStage == .completed && !plan.isEmpty ? planName.uppercased() + " COMPLETE" : currentStage.title
        let message = currentStage == .completed ? planDoneMessage : entryCue(for: currentStage)
        stageTitle = title
        statusText = message
        holdProgress = currentStage == .completed ? 1 : 0
    }

    /// Says once what the user can say, after the opening instruction.
    func announceVoiceCommands() { sayLine("commands") }

    /// Where a button begins, and where it goes back to if the feet leave the camera:
    /// Yoi for the whole lesson and Gedan-barai, otherwise the button's first move.
    private var startStage: StanceStage {
        guard let first = plan.first, first != .move1Step else { return .findBody }
        return first
    }

    private var planDoneMessage: String { "Great work! You finished \(planName)." }

    func start(stanceNumber: Int) {
        stopSpeaking()  // Practice Again: start the recordings fresh
        let chosen = Self.plan(for: stanceNumber)
        plan = chosen?.stages ?? []
        planName = chosen?.name ?? ""
        pendingPlanCue = nil
        // Only Gedan-barai (move 1) begins in Yoi; the other buttons open straight on their first move.
        let targetStage = startStage
        // First the name and "face the camera", then help to get the whole body in the
        // picture, then the move's first instruction.
        let intro = chosen.map { "\($0.name). Face the camera in Yoi." } ?? "Face the camera in Yoi."
        firstInstruction = targetStage == .findBody ? nil : entryCue(for: targetStage)
        isPractising = true
        isPlacing = true
        isPaused = false
        placedSince = nil
        passedAStep = false
        quietUntil = UIAccessibility.isVoiceOverRunning ? Date().addingTimeInterval(voiceOverTurnSeconds) : .distantPast
        watchForNobody()

        currentStage = targetStage
        stageEnteredTime = Date()
        stageSuccessStartTime = nil
        settledStartTime = nil
        lastSpokenCue = ""
        lastSpokenTime = .distantPast

        DispatchQueue.main.async {
            self.stageTitle = targetStage.title
            self.statusText = intro
            self.isPlacingPhone = true
            self.isStanceValid = false
            self.holdProgress = 0
        }
        speak(intro, interrupt: true)
    }

    func process(landmarks: [NormalizedLandmark], worldLandmarks: [Landmark], bufferSize: CGSize = CGSize(width: 480, height: 640)) {
        lastPoseAt = Date()
        guard !isPaused else { return }
        if isPlacing {
            checkPlacement(landmarks, bufferSize: bufferSize)
            return
        }
        guard landmarks.count >= 33,
              worldLandmarks.count >= 33 else {
            stageSuccessStartTime = nil
            settledStartTime = nil
            if framingProblemSince == nil { framingProblemSince = Date() }
            if noBodySince == nil { noBodySince = Date() }
            // Nobody at all for a few seconds: the phone is probably not facing the user.
            let lost = Date().timeIntervalSince(noBodySince ?? Date()) > 4
            let msg = lost ? Self.cueNoBody : "Step back until your whole body is in view."
            DispatchQueue.main.async {
                if !self.bodyPoints.isEmpty { self.bodyPoints = [] }
                if self.holdProgress != 0 { self.holdProgress = 0 }
                if self.statusText != msg { self.statusText = msg }
            }
            speakIfChanged(msg)
            return
        }

        let points = landmarks.map { CGPoint(x: CGFloat($0.x), y: CGFloat($0.y)) }
        noBodySince = nil

        // Head to toe: the head must be in the picture, and the body not off to one side.
        if let framing = framingCue(landmarks) {
            stageSuccessStartTime = nil
            settledStartTime = nil
            if framingProblemSince == nil { framingProblemSince = Date() }
            let title = currentStage.title
            DispatchQueue.main.async {
                self.bufferSize = bufferSize
                self.bodyPoints = points
                if self.currentStage != .completed {
                    if self.holdProgress != 0 { self.holdProgress = 0 }
                    if self.stageTitle != title { self.stageTitle = title }
                    if self.statusText != framing { self.statusText = framing }
                }
            }
            if currentStage != .completed { speakIfChanged(framing) }
            return
        }

        // Check ankles stay inside frame (preserve completion state when walking up to phone)
        let leftAnkle2D = landmarks[LandmarkIndex.leftAnkle]
        let rightAnkle2D = landmarks[LandmarkIndex.rightAnkle]
        let anklesInFrame = (leftAnkle2D.visibility ?? 0) >= 0.20 &&
                            (rightAnkle2D.visibility ?? 0) >= 0.20 &&
                            leftAnkle2D.y > 0.05 && leftAnkle2D.y < 0.99 &&
                            rightAnkle2D.y > 0.05 && rightAnkle2D.y < 0.99

        if !anklesInFrame {
            stageSuccessStartTime = nil
            settledStartTime = nil
            if framingProblemSince == nil { framingProblemSince = Date() }
            if currentStage != startStage && currentStage != .completed {
                currentStage = startStage
                stageEnteredTime = Date()
            }
            let msg = currentStage == .completed ? statusText : "Step back slightly so your feet stay in view."
            let title = currentStage.title
            DispatchQueue.main.async {
                self.bufferSize = bufferSize
                self.bodyPoints = points
                if self.currentStage != .completed {
                    if self.holdProgress != 0 { self.holdProgress = 0 }
                    if self.stageTitle != title { self.stageTitle = title }
                    if self.statusText != msg { self.statusText = msg }
                }
            }
            if currentStage != .completed {
                speakIfChanged(msg)
            }
            return
        }

        // The whole body is in view again after a framing problem: say so, then carry on.
        if let since = framingProblemSince {
            framingProblemSince = nil
            // Only after a real problem (not a one-frame flicker), and not over and over.
            if currentStage != .completed, Date().timeIntervalSince(since) > 1.5,
               Date().timeIntervalSince(lastBodyConfirm) > 10 {
                lastBodyConfirm = Date()
                speak(Self.cueBodyInView, interrupt: true)
                let again = entryCue(for: currentStage)
                DispatchQueue.main.async { self.speak(again, interrupt: false) }
            }
        }

        // 3D worldLandmarks
        let leftShoulder = worldLandmarks[LandmarkIndex.leftShoulder]
        let rightShoulder = worldLandmarks[LandmarkIndex.rightShoulder]
        let leftElbow = worldLandmarks[LandmarkIndex.leftElbow]
        let rightElbow = worldLandmarks[LandmarkIndex.rightElbow]
        let leftWrist = worldLandmarks[LandmarkIndex.leftWrist]
        let rightWrist = worldLandmarks[LandmarkIndex.rightWrist]

        let leftHip = worldLandmarks[LandmarkIndex.leftHip]
        let rightHip = worldLandmarks[LandmarkIndex.rightHip]
        let leftKnee = worldLandmarks[LandmarkIndex.leftKnee]
        let rightKnee = worldLandmarks[LandmarkIndex.rightKnee]
        let leftAnkle = worldLandmarks[LandmarkIndex.leftAnkle]
        let rightAnkle = worldLandmarks[LandmarkIndex.rightAnkle]

        let rawLeftKnee = calculate3DAngle(a: leftHip, b: leftKnee, c: leftAnkle)
        let rawRightKnee = calculate3DAngle(a: rightHip, b: rightKnee, c: rightAnkle)
        let rawLeftElbow = calculate3DAngle(a: leftShoulder, b: leftElbow, c: leftWrist)
        let rawRightElbow = calculate3DAngle(a: rightShoulder, b: rightElbow, c: rightWrist)
        let rawTorso = calculate3DAngle(a: leftShoulder, b: leftHip, c: leftKnee)
        let rawRightTorso = calculate3DAngle(a: rightShoulder, b: rightHip, c: rightKnee)

        // Multi-axis stride ratio
        let legLength3D = max(
            0.3,
            distance3D(a: leftHip, b: leftKnee) + distance3D(a: leftKnee, b: leftAnkle)
        )
        let ankleDist3D = hypot(Double(leftAnkle.x - rightAnkle.x), Double(leftAnkle.z - rightAnkle.z))
        let ratio3D = ankleDist3D / legLength3D

        let leftHip2D = landmarks[LandmarkIndex.leftHip]
        let rightHip2D = landmarks[LandmarkIndex.rightHip]
        let leftKnee2D = landmarks[LandmarkIndex.leftKnee]
        let legLength2D = max(
            0.1,
            hypot(Double(leftHip2D.x - leftKnee2D.x), Double(leftHip2D.y - leftKnee2D.y)) +
            hypot(Double(leftKnee2D.x - leftAnkle2D.x), Double(leftKnee2D.y - leftAnkle2D.y))
        )
        let dx2D = abs(Double(leftAnkle2D.x - rightAnkle2D.x))
        let dy2D = abs(Double(leftAnkle2D.y - rightAnkle2D.y))
        let ratio2D = hypot(dx2D, dy2D) / legLength2D

        let rawStrideRatio = max(ratio3D, ratio2D)

        let smoothLeftKnee = smooth(rawLeftKnee, history: &leftKneeHistory)
        let smoothRightKnee = smooth(rawRightKnee, history: &rightKneeHistory)
        let smoothLeftElbow = smooth(rawLeftElbow, history: &leftElbowHistory)
        let smoothRightElbow = smooth(rawRightElbow, history: &rightElbowHistory)
        let smoothTorso = smooth(rawTorso, history: &torsoHistory)
        let smoothRightTorso = smooth(rawRightTorso, history: &rightTorsoHistory)
        let smoothStrideRatio = smooth(rawStrideRatio, history: &strideRatioHistory)

        // MARK: - Scale-Invariant Left vs. Right Orientation (Mirrored Front-Camera Space)
        let nose2D = landmarks[LandmarkIndex.nose]
        let leftShoulder2D = landmarks[LandmarkIndex.leftShoulder]
        let rightShoulder2D = landmarks[LandmarkIndex.rightShoulder]

        let midShoulderX2D = Double(leftShoulder2D.x + rightShoulder2D.x) / 2.0
        let midShoulderY2D = Double(leftShoulder2D.y + rightShoulder2D.y) / 2.0
        let midHipY2D = Double(leftHip2D.y + rightHip2D.y) / 2.0

        let torsoHeight2D = max(0.08, abs(midHipY2D - midShoulderY2D))
        let shoulderWidth2D = abs(Double(leftShoulder2D.x - rightShoulder2D.x))
        let shoulderAspect = shoulderWidth2D / torsoHeight2D

        // Facing camera (Yoi)
        let isFacingCamera = (shoulderWidth2D > 0.025) &&
                             (abs(Double(nose2D.x) - midShoulderX2D) <= max(0.08, shoulderWidth2D * 0.95)) &&
                             (smoothStrideRatio < 0.50)

        // Turned LEFT (Moves 1 & 2)
        let faceTurnedLeft = (Double(nose2D.x) >= midShoulderX2D - 0.035)
        let torsoTurnedLeft = (shoulderAspect < 0.72) &&
                              (Double(leftShoulder2D.x) >= Double(rightShoulder2D.x) - 0.16)

        // Turned RIGHT (Moves 3 & 4 — 180° opposite direction)
        let faceTurnedRight = (Double(nose2D.x) <= midShoulderX2D + 0.035)

        // Lead-foot progression checks
        let rightFootSteppedForwardLeft = (Double(rightAnkle2D.x) > Double(leftAnkle2D.x) + 0.03) ||
                                          (Double(rightAnkle.z) < Double(leftAnkle.z) - 0.08)

        let rightFootLeadRight = (Double(rightAnkle2D.x) < Double(leftAnkle2D.x) - 0.03) ||
                                 (Double(rightAnkle.z) < Double(leftAnkle.z) - 0.08)

        let leftFootSteppedForwardRight = (Double(leftAnkle2D.x) < Double(rightAnkle2D.x) - 0.03) ||
                                          (Double(leftAnkle.z) < Double(rightAnkle.z) - 0.08)

        // MARK: - Loose-Clothing / Sweater & Baggy-Pants Tolerant 3D Arm & Hand Checks
        // Gedan-barai (Downward Block)
        let leftArmDropAngle = calculate3DAngle(a: leftHip, b: leftShoulder, c: leftWrist)
        let leftWristBelowShoulder = Double(leftWrist.y) > Double(leftShoulder.y) + 0.04
        let isLeftDownBlock = (smoothLeftElbow >= 115) &&
                              leftWristBelowShoulder &&
                              (leftArmDropAngle >= 20.0 && leftArmDropAngle <= 75.0)

        let rightArmDropAngle = calculate3DAngle(a: rightHip, b: rightShoulder, c: rightWrist)
        let rightWristBelowShoulder = Double(rightWrist.y) > Double(rightShoulder.y) + 0.04
        let isRightDownBlock = (smoothRightElbow >= 115) &&
                               rightWristBelowShoulder &&
                               (rightArmDropAngle >= 20.0 && rightArmDropAngle <= 75.0)

        // Chudan Oi-zuki (Chest-level Lunge Punch)
        let rightWristAtChestHeight = abs(Double(rightWrist.y) - Double(rightShoulder.y)) < 0.30
        let rightWristExtended = distance3D(a: rightWrist, b: rightShoulder) > 0.30
        let isRightPunchExtended = (smoothRightElbow >= 120) && rightWristAtChestHeight && rightWristExtended

        let leftWristAtChestHeight = abs(Double(leftWrist.y) - Double(leftShoulder.y)) < 0.30
        let leftWristExtended = distance3D(a: leftWrist, b: leftShoulder) > 0.30
        let isLeftPunchExtended = (smoothLeftElbow >= 120) && leftWristAtChestHeight && leftWristExtended

        // Age-uke (Rising Block): forearm raised above shoulder/head level, elbow 75°–125°
        let isRightAgeUke = (smoothRightElbow >= 75 && smoothRightElbow <= 125) &&
                            (Double(rightWrist.y) < Double(rightShoulder.y) - 0.05)
        let isLeftAgeUke = (smoothLeftElbow >= 75 && smoothLeftElbow <= 125) &&
                           (Double(leftWrist.y) < Double(leftShoulder.y) - 0.05)

        // Chambered fist (Hikite)
        let leftWrist2D = landmarks[LandmarkIndex.leftWrist]
        let isLeftChambered = (smoothLeftElbow < 112) ||
                              (distance3D(a: leftWrist, b: leftHip) < 0.30) ||
                              ((leftWrist2D.visibility ?? 0) < 0.45)

        let rightWrist2D = landmarks[LandmarkIndex.rightWrist]
        let isRightChambered = (smoothRightElbow < 112) ||
                               (distance3D(a: rightWrist, b: rightHip) < 0.30) ||
                               ((rightWrist2D.visibility ?? 0) < 0.45)

        let isSettled = checkIfSettled(
            leftKnee: smoothLeftKnee,
            rightKnee: smoothRightKnee,
            strideRatio: smoothStrideRatio
        )

        let rawStepResult = evaluateGuidedStep(
            isFacingCamera: isFacingCamera,
            torsoTurnedLeft: torsoTurnedLeft,
            faceTurnedLeft: faceTurnedLeft,
            faceTurnedRight: faceTurnedRight,
            rightFootSteppedForwardLeft: rightFootSteppedForwardLeft,
            rightFootLeadRight: rightFootLeadRight,
            leftFootSteppedForwardRight: leftFootSteppedForwardRight,
            leftKnee: smoothLeftKnee,
            rightKnee: smoothRightKnee,
            isLeftDownBlock: isLeftDownBlock,
            isRightDownBlock: isRightDownBlock,
            isRightPunchExtended: isRightPunchExtended,
            isLeftPunchExtended: isLeftPunchExtended,
            isLeftAgeUke: isLeftAgeUke,
            isRightAgeUke: isRightAgeUke,
            isLeftChambered: isLeftChambered,
            isRightChambered: isRightChambered,
            torsoAngle: smoothTorso,
            strideRatio: smoothStrideRatio,
            isSettled: isSettled
        )
        let stepResult = applyPlan(to: rawStepResult)

        let newTitle = currentStage == .completed && !plan.isEmpty ? planName.uppercased() + " COMPLETE" : currentStage.title
        let newValid = (currentStage == .completed)

        let leftTitle: String
        let rightTitle: String
        let leftHint: String
        let rightHint: String
        let leftGood: Bool
        let rightGood: Bool

        switch currentStage {
        case .findBody, .comboResetYoi:
            leftTitle = "Left Knee"
            rightTitle = "Right Knee"
            leftHint = "Target > 138°"
            rightHint = "Target > 138°"
            leftGood = (smoothLeftKnee >= 138)
            rightGood = (smoothRightKnee >= 138)
        case .move1Step, .move1Knee, .move1BackLeg, .move1DownBlock, .move4StepForward, .move4StanceAndPunch, .move5TurnAndStep, .move5StanceAndBlock, .move7AgeUke, .comboMove1, .comboMove4, .comboMove5, .completed:
            leftTitle = "Left Front Knee"
            rightTitle = "Right Back Knee"
            leftHint = "Target 70°–152°"
            rightHint = "Target > 128°"
            leftGood = (smoothLeftKnee >= 70 && smoothLeftKnee <= 152)
            rightGood = (smoothRightKnee >= 128)
        case .move2Step, .move2KneeAndBackLeg, .move2PunchAndHold, .move3TurnAndStep, .move3StanceAndBlock, .move6AgeUke, .move8AgeUke, .comboMove2, .comboMove3:
            leftTitle = "Left Back Knee"
            rightTitle = "Right Front Knee"
            leftHint = "Target > 128°"
            rightHint = "Target 70°–152°"
            leftGood = (smoothLeftKnee >= 128)
            rightGood = (smoothRightKnee >= 70 && smoothRightKnee <= 152)
        }

        DispatchQueue.main.async {
            self.bufferSize = bufferSize
            self.bodyPoints = points
            self.frontKneeAngle = smoothLeftKnee
            self.backKneeAngle = smoothRightKnee
            self.frontKneeGood = leftGood
            self.backKneeGood = rightGood
            self.leftKneeTitle = leftTitle
            self.rightKneeTitle = rightTitle
            self.leftTargetHint = leftHint
            self.rightTargetHint = rightHint
            self.holdProgress = stepResult.progress
            if self.stageTitle != newTitle { self.stageTitle = newTitle }
            if self.isStanceValid != newValid { self.isStanceValid = newValid }
            if self.statusText != stepResult.message { self.statusText = stepResult.message }
        }

        // A hunched back is said out loud in every stance, using Shaden's own back check
        // (the same angle and limit as in her punch steps). It's measured on both sides and
        // the straighter side counts, because the front leg's bend also closes that angle.
        // It doesn't stop the hold.
        let backBent = max(smoothTorso, smoothRightTorso) < 118 && currentStage != .findBody && currentStage != .completed
        if backBent, !stepResult.interrupt, CoachLines.ids(for: stepResult.message) == ["good_hold"] {
            speakIfChanged("Keep your chest upright.")
        } else if let cue = stepResult.spokenCue {
            if stepResult.interrupt {
                speak(cue, interrupt: true)
            } else {
                speakIfChanged(cue)
            }
        }
    }

    private func checkIfSettled(leftKnee: Double, rightKnee: Double, strideRatio: Double) -> Bool {
        defer {
            prevLeftKnee = leftKnee
            prevRightKnee = rightKnee
            prevStrideRatio = strideRatio
        }

        guard let pLeft = prevLeftKnee,
              let pRight = prevRightKnee,
              let pRatio = prevStrideRatio else {
            settledStartTime = Date()
            return false
        }

        let leftDelta = abs(leftKnee - pLeft)
        let rightDelta = abs(rightKnee - pRight)
        let ratioDelta = abs(strideRatio - pRatio)

        let isMoving = (leftDelta > 11.0) || (rightDelta > 11.0) || (ratioDelta > 0.13)

        if isMoving {
            settledStartTime = nil
            return false
        }

        let now = Date()
        if settledStartTime == nil {
            settledStartTime = now
        }

        return now.timeIntervalSince(settledStartTime!) >= settleDelaySeconds
    }

    private struct StepEvaluation {
        let message: String
        let progress: Double
        let spokenCue: String?
        let interrupt: Bool
    }

    private func evaluateGuidedStep(
        isFacingCamera: Bool,
        torsoTurnedLeft: Bool,
        faceTurnedLeft: Bool,
        faceTurnedRight: Bool,
        rightFootSteppedForwardLeft: Bool,
        rightFootLeadRight: Bool,
        leftFootSteppedForwardRight: Bool,
        leftKnee: Double,
        rightKnee: Double,
        isLeftDownBlock: Bool,
        isRightDownBlock: Bool,
        isRightPunchExtended: Bool,
        isLeftPunchExtended: Bool,
        isLeftAgeUke: Bool,
        isRightAgeUke: Bool,
        isLeftChambered: Bool,
        isRightChambered: Bool,
        torsoAngle: Double,
        strideRatio: Double,
        isSettled: Bool
    ) -> StepEvaluation {
        let now = Date()
        let justEnteredStage = now.timeIntervalSince(stageEnteredTime) < briefMoveWindowSeconds

        if currentStage != .findBody && currentStage != .comboResetYoi && currentStage != .completed && (justEnteredStage || !isSettled) {
            stageSuccessStartTime = nil
            return StepEvaluation(
                message: statusText,
                progress: 0,
                spokenCue: nil,
                interrupt: false
            )
        }

        switch currentStage {
        case .findBody:
            if !isFacingCamera || leftKnee < 138 || rightKnee < 138 {
                stageSuccessStartTime = nil
                let msg = "Stand straight in Yoi facing the camera."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            }
            let msg = "I see you in Yoi. Hold still."
            if let prog = checkHold(duration: 0.8) {
                return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
            } else {
                transitionTo(.move1Step)
                let transition = "Move 1. Turn left into Zenkutsu-dachi, left front stance, and prepare your left foot forward."
                return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
            }

        // MARK: - MOVE 1 (Left Zenkutsu-dachi + Left Gedan-barai)
        case .move1Step:
            if !torsoTurnedLeft {
                stageSuccessStartTime = nil
                let msg = "Turn your shoulders and hips 90 degrees to your left."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !faceTurnedLeft {
                stageSuccessStartTime = nil
                let msg = "Turn your head and face left to look over your left shoulder."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if strideRatio < 0.45 {
                stageSuccessStartTime = nil
                let msg = "Step your left foot forward into Zenkutsu-dachi."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Good left turn and step! Hold right there."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move1Knee)
                    let transition = "Now bend your front left knee forward."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move1Knee:
            if !faceTurnedLeft {
                stageSuccessStartTime = nil
                let msg = "Keep your face turned left looking over your front foot."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee > 152 {
                stageSuccessStartTime = nil
                let msg = "Bend your front left knee a bit more."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 70 {
                stageSuccessStartTime = nil
                let msg = "Too deep—come up a little bit."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Nice front knee bend. Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move1BackLeg)
                    let transition = "Now straighten your back right leg."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move1BackLeg:
            if leftKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Keep your front left knee bent."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back right leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Stance looks good! Now set your hands."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move1DownBlock)
                    let transition = "Gedan-barai! Left downward block. Angle your left arm down at 45 degrees and pull your right hikite to your hip."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move1DownBlock:
            if !faceTurnedLeft {
                stageSuccessStartTime = nil
                let msg = "Keep your head and face looking left over your block."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Keep your front left knee bent."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Keep your back right leg straight."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftDownBlock {
                stageSuccessStartTime = nil
                let msg = "Angle your left arm forward and down at about 45 degrees."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your right hikite back tight onto your right hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Strong Gedan-barai! Hold Move 1."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move2Step)
                    let transition = "Move 2. Stay facing left and step your right foot forward into Zenkutsu-dachi."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        // MARK: - MOVE 2 (Right Zenkutsu-dachi + Right Chudan Oi-zuki)
        case .move2Step:
            if !faceTurnedLeft {
                stageSuccessStartTime = nil
                let msg = "Keep your face turned left as you step your right foot forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !rightFootSteppedForwardLeft || strideRatio < 0.45 {
                stageSuccessStartTime = nil
                let msg = "Step your right foot forward past your left foot."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Good right step facing left! Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move2KneeAndBackLeg)
                    let transition = "Bend your front right knee and lock your back left leg."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move2KneeAndBackLeg:
            if !faceTurnedLeft {
                stageSuccessStartTime = nil
                let msg = "Keep looking left over your front right knee."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee > 152 {
                stageSuccessStartTime = nil
                let msg = "Bend your front right knee forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee < 70 {
                stageSuccessStartTime = nil
                let msg = "Too deep—raise your hips slightly."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back left leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Great Zenkutsu-dachi! Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move2PunchAndHold)
                    let transition = "Chudan Oi-zuki! Right lunge punch straight forward at chest height, left hikite to your hip."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move2PunchAndHold:
            if !faceTurnedLeft {
                stageSuccessStartTime = nil
                let msg = "Keep your face and eyes looking left along your punch."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Keep your front right knee bent."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Keep your back left leg straight."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightPunchExtended {
                stageSuccessStartTime = nil
                let msg = "Extend your right Oi-zuki straight forward at chest height."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your left hikite back onto your left hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if torsoAngle < 118 {
                stageSuccessStartTime = nil
                let msg = "Keep your chest upright."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Strong Oi-zuki! Hold steady."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move3TurnAndStep)
                    let transition = "Move 3. Turn 180 degrees to your right into Zenkutsu-dachi with your right foot forward."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        // MARK: - MOVE 3 (Turn 180° Right -> Right Zenkutsu-dachi + Right Gedan-barai)
        case .move3TurnAndStep:
            if !rightFootLeadRight || strideRatio < 0.45 {
                stageSuccessStartTime = nil
                let msg = "Turn 180 degrees to your right and step your right foot forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Good 180-degree right turn! Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move3StanceAndBlock)
                    let transition = "Gedan-barai! Right downward block. Bend your front right knee and lock your back left leg."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move3StanceAndBlock:
            if rightKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Bend your front right knee forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee < 70 {
                stageSuccessStartTime = nil
                let msg = "Too deep—raise your hips slightly."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back left leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightDownBlock {
                stageSuccessStartTime = nil
                let msg = "Angle your right arm forward and down at about 45 degrees."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your left hikite tight onto your left hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Strong Move 3 Gedan-barai! Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move4StepForward)
                    let transition = "Move 4. Stay facing right and step your left foot forward into Zenkutsu-dachi."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        // MARK: - MOVE 4 (Stay Facing Right -> Left Zenkutsu-dachi + Left Chudan Oi-zuki)
        case .move4StepForward:
            if !faceTurnedRight {
                stageSuccessStartTime = nil
                let msg = "Keep facing right as you step your left foot forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !leftFootSteppedForwardRight || strideRatio < 0.45 {
                stageSuccessStartTime = nil
                let msg = "Step your left foot forward past your right foot."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Good left step facing right! Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move4StanceAndPunch)
                    let transition = "Chudan Oi-zuki! Left lunge punch straight forward at chest height, right hikite to your hip."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move4StanceAndPunch:
            if !faceTurnedRight {
                stageSuccessStartTime = nil
                let msg = "Keep looking right along your left punch."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Bend your front left knee forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 70 {
                stageSuccessStartTime = nil
                let msg = "Too deep—come up slightly."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back right leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftPunchExtended {
                stageSuccessStartTime = nil
                let msg = "Extend your left Oi-zuki straight forward at chest height."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your right hikite back onto your right hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if torsoAngle < 118 {
                stageSuccessStartTime = nil
                let msg = "Keep your chest upright."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Awesome Move 4 Oi-zuki! Hold steady."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move5TurnAndStep)
                    let transition = "Move 5. Turn 90 degrees left to face forward into Zenkutsu-dachi with your left foot forward."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        // MARK: - MOVE 5 (Turn 90° Left -> Face Forward -> Left Zenkutsu-dachi + Left Gedan-barai)
        case .move5TurnAndStep:
            if strideRatio < 0.45 {
                stageSuccessStartTime = nil
                let msg = "Turn 90° left to face forward and step your left foot into Zenkutsu-dachi."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Good turn toward the front! Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move5StanceAndBlock)
                    let transition = "Gedan-barai! Left downward block. Bend your front left knee and lock your back right leg."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move5StanceAndBlock:
            if leftKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Bend your front left knee forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 70 {
                stageSuccessStartTime = nil
                let msg = "Too deep—come up slightly."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back right leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftDownBlock {
                stageSuccessStartTime = nil
                let msg = "Angle your left arm forward and down at about 45 degrees."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your right hikite back tight onto your right hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Great Move 5 Gedan-barai! Hold."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move6AgeUke)
                    let transition = "Move 6. Step right forward into Zenkutsu-dachi with right Age-uke rising block."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        // MARK: - MOVES 6–8 (Age-uke Rising Blocks)
        case .move6AgeUke:
            if rightKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Bend your front right knee forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back left leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightAgeUke {
                stageSuccessStartTime = nil
                let msg = "Raise your right forearm above your forehead with your elbow bent around 90 degrees."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your left hikite tight onto your left hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Strong right Age-uke! Hold Move 6."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move7AgeUke)
                    let transition = "Move 7. Step left forward with left Age-uke rising block."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move7AgeUke:
            if leftKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Bend your front left knee forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if rightKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back right leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftAgeUke {
                stageSuccessStartTime = nil
                let msg = "Raise your left forearm above your forehead with your elbow bent around 90 degrees."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your right hikite tight onto your right hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Strong left Age-uke! Hold Move 7."
                if let prog = checkHold(duration: requiredHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.move8AgeUke)
                    let transition = "Move 8. Step right forward with right Age-uke rising block."
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .move8AgeUke:
            if rightKnee > 154 {
                stageSuccessStartTime = nil
                let msg = "Bend your front right knee forward."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if leftKnee < 128 {
                stageSuccessStartTime = nil
                let msg = "Straighten your back left leg behind you."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isRightAgeUke {
                stageSuccessStartTime = nil
                let msg = "Raise your right forearm above your forehead with your elbow bent around 90 degrees."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else if !isLeftChambered {
                stageSuccessStartTime = nil
                let msg = "Pull your left hikite tight onto your left hip."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Awesome Move 8 Age-uke! Hold."
                if let prog = checkHold(duration: finalHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    currentStage = .completed
                    playStepLockFeedback(isFinal: true)
                    let doneMsg = "Incredible! You completed Moves 1 through 8 of Heian Shodan!"
                    return StepEvaluation(message: doneMsg, progress: 1.0, spokenCue: doneMsg, interrupt: true)
                }
            }

        // MARK: - FULL COMBO: MOVES 1 -> 2 -> 3 -> 4 -> 5 TOGETHER
        case .comboResetYoi:
            if !isFacingCamera || leftKnee < 138 || rightKnee < 138 {
                stageSuccessStartTime = nil
                let msg = "Return to Yoi facing the camera to start the 5-move combo."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            }
            let msg = "Ready in Yoi! Hold still."
            if let prog = checkHold(duration: 0.8) {
                return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
            } else {
                transitionTo(.comboMove1)
                let transition = "Combo Move 1: Turn left into Zenkutsu-dachi, Gedan-barai!"
                return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
            }

        case .comboMove1:
            let move1Ready = faceTurnedLeft &&
                             (leftKnee >= 70 && leftKnee <= 154) &&
                             (rightKnee >= 128) &&
                             isLeftDownBlock &&
                             isRightChambered

            if !move1Ready {
                stageSuccessStartTime = nil
                let msg = "Combo Move 1: Left Zenkutsu-dachi, Gedan-barai angled down."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Combo Move 1 locked! Hold."
                if let prog = checkHold(duration: 0.9) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.comboMove2)
                    let transition = "Combo Move 2: Step right forward, Chudan Oi-zuki!"
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .comboMove2:
            let move2Ready = faceTurnedLeft &&
                             rightFootSteppedForwardLeft &&
                             (rightKnee >= 70 && rightKnee <= 154) &&
                             (leftKnee >= 128) &&
                             isRightPunchExtended &&
                             isLeftChambered

            if !move2Ready {
                stageSuccessStartTime = nil
                let msg = "Combo Move 2: Right Zenkutsu-dachi, right Chudan Oi-zuki."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Combo Move 2 locked! Hold."
                if let prog = checkHold(duration: 0.9) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.comboMove3)
                    let transition = "Combo Move 3: Turn 180 degrees right, Gedan-barai!"
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .comboMove3:
            let move3Ready = rightFootLeadRight &&
                             (rightKnee >= 70 && rightKnee <= 154) &&
                             (leftKnee >= 128) &&
                             isRightDownBlock &&
                             isLeftChambered

            if !move3Ready {
                stageSuccessStartTime = nil
                let msg = "Combo Move 3: Right Zenkutsu-dachi, right Gedan-barai."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Combo Move 3 locked! Hold."
                if let prog = checkHold(duration: 0.9) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.comboMove4)
                    let transition = "Combo Move 4: Step left forward, Chudan Oi-zuki!"
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .comboMove4:
            let move4Ready = faceTurnedRight &&
                             leftFootSteppedForwardRight &&
                             (leftKnee >= 70 && leftKnee <= 154) &&
                             (rightKnee >= 128) &&
                             isLeftPunchExtended &&
                             isRightChambered

            if !move4Ready {
                stageSuccessStartTime = nil
                let msg = "Combo Move 4: Left Zenkutsu-dachi, left Chudan Oi-zuki."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Combo Move 4 locked! Hold."
                if let prog = checkHold(duration: 0.9) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    transitionTo(.comboMove5)
                    let transition = "Combo Move 5: Turn 90 degrees left to face forward, Gedan-barai!"
                    return StepEvaluation(message: transition, progress: 0, spokenCue: transition, interrupt: true)
                }
            }

        case .comboMove5:
            let move5Ready = (leftKnee >= 70 && leftKnee <= 154) &&
                             (rightKnee >= 128) &&
                             isLeftDownBlock &&
                             isRightChambered

            if !move5Ready {
                stageSuccessStartTime = nil
                let msg = "Combo Move 5: Face forward, left Zenkutsu-dachi, left Gedan-barai."
                return StepEvaluation(message: msg, progress: 0, spokenCue: msg, interrupt: false)
            } else {
                let msg = "Awesome 5-move combo! Hold your final Gedan-barai."
                if let prog = checkHold(duration: finalHoldSeconds) {
                    return StepEvaluation(message: msg, progress: prog, spokenCue: msg, interrupt: false)
                } else {
                    currentStage = .completed
                    playStepLockFeedback(isFinal: true)
                    let doneMsg = "Incredible! You completed Moves 1 through 5 and the full combination!"
                    return StepEvaluation(message: doneMsg, progress: 1.0, spokenCue: doneMsg, interrupt: true)
                }
            }

        case .completed:
            return StepEvaluation(
                message: "Incredible! You completed Moves 1 through 8 of Heian Shodan!",
                progress: 1.0,
                spokenCue: nil,
                interrupt: false
            )
        }
    }

    /// Swaps in the move button's own cues: the cue for a skipped-to move, and its finish.
    private func applyPlan(to result: StepEvaluation) -> StepEvaluation {
        guard !plan.isEmpty else { return result }
        if currentStage == .completed {
            let spoken = (result.spokenCue != nil || pendingPlanCue != nil) ? planDoneMessage : nil
            pendingPlanCue = nil
            return StepEvaluation(message: planDoneMessage, progress: 1.0, spokenCue: spoken, interrupt: true)
        }
        if let cue = pendingPlanCue {
            pendingPlanCue = nil
            return StepEvaluation(message: cue, progress: 0, spokenCue: cue, interrupt: true)
        }
        return result
    }

    /// True when a move just ended and another begins, so the next instruction is
    /// preceded by "that move is done, get ready".
    private var announceNextMove = false

    private func transitionTo(_ requestedStage: StanceStage) {
        if !isSkipping, currentStage != .findBody { passedAStep = true }
        let fromMove = currentStage.moveNumber
        defer {
            if let from = fromMove, let to = currentStage.moveNumber, from != to { announceNextMove = true }
        }
        var nextStage = requestedStage
        if !plan.isEmpty {
            if currentStage == .findBody {
                nextStage = plan[0]
            } else if let index = plan.firstIndex(of: currentStage) {
                guard index + 1 < plan.count else {
                    // Last step of this move button: finish instead of going on to the next move.
                    currentStage = .completed
                    stageEnteredTime = Date()
                    stageSuccessStartTime = nil
                    settledStartTime = nil
                    pendingPlanCue = planDoneMessage
                    playStepLockFeedback(isFinal: true)
                    return
                }
                nextStage = plan[index + 1]
            }
            if nextStage != requestedStage { pendingPlanCue = entryCue(for: nextStage) }
        }
        currentStage = nextStage
        stageEnteredTime = Date()
        stageSuccessStartTime = nil
        settledStartTime = nil
        playStepLockFeedback(isFinal: false)
    }

    private func checkHold(duration: TimeInterval) -> Double? {
        let now = Date()
        if stageSuccessStartTime == nil {
            stageSuccessStartTime = now
        }
        let elapsed = now.timeIntervalSince(stageSuccessStartTime!)
        if elapsed >= duration {
            stageSuccessStartTime = nil
            return nil
        }
        return min(0.99, elapsed / duration)
    }

    private func playStepLockFeedback(isFinal: Bool) {
        if SettingKey.isOn(SettingKey.vibration, default: false) {
            DispatchQueue.main.async {
                self.hapticGenerator.notificationOccurred(.success)
            }
        }
        if SettingKey.isOn(SettingKey.sounds, default: true) {
            AudioServicesPlaySystemSound(isFinal ? 1025 : 1057)
        }
    }

    /// The camera flickers between tips frame to frame, so a tip is spoken when it has
    /// been the main one over the last 1.5 seconds (not only when perfectly steady), and
    /// again every 8 seconds while the user is still stuck on it.
    private var recentTips: [(time: Date, text: String)] = []

    private func speakIfChanged(_ text: String) {
        let now = Date()
        recentTips.append((now, text))
        recentTips.removeAll { now.timeIntervalSince($0.time) > 1.5 }
        guard let first = recentTips.first, now.timeIntervalSince(first.time) >= 1.0 else { return }
        let counts = Dictionary(recentTips.map { ($0.text, 1) }, uniquingKeysWith: +)
        guard let (top, n) = counts.max(by: { $0.value < $1.value }),
              Double(n) / Double(recentTips.count) >= 0.5 else { return }
        guard !isCurrentlySpeaking, now >= quietUntil else { return }
        let isNewFeedback = (top != lastSpokenCue)
        let isStuckReminder = now.timeIntervalSince(lastSpokenTime) >= 8.0
        guard isNewFeedback || isStuckReminder else { return }
        speak(top, interrupt: false)
    }

    private func speak(_ text: String, interrupt: Bool) {
        lastSpokenCue = text
        lastSpokenTime = Date()
        if interrupt { lastInstruction = text }

        let speed = SpeakingSpeed(rawValue: UserDefaults.standard.string(forKey: SettingKey.speakingSpeed) ?? "") ?? .normal
        var items = voiceItems(for: text)
        if interrupt && announceNextMove {
            announceNextMove = false
            items = voiceItems(for: Self.cueNextMove) + items
        }
        DispatchQueue.main.async {
            self.speechSpeed = speed
            // A new step's instruction replaces tips still waiting, but never cuts off
            // the line being said.
            if interrupt { self.voiceQueue.removeAll() }
            items.forEach(self.enqueue)
        }
    }

    // MARK: - Voice: one queue, nothing ever overlaps
    // Every line is one of the short lines in CoachLines. A recording named
    // "<ar|en>_<id>.mp3" plays if there is one; otherwise the iPhone voice says it.
    private enum VoiceItem: Equatable {
        case clip(URL)
        case speech(String)
    }
    private var voiceQueue: [VoiceItem] = []
    private var currentUtterance: AVSpeechUtterance?
    /// If a line never reports that it finished (the audio route changed, the microphone
    /// started, ...), this moves the queue on anyway so the coach can't go silent for good.
    private var watchdog: DispatchWorkItem?
    private var speechSpeed: SpeakingSpeed = .normal

    private func voiceItems(for english: String) -> [VoiceItem] {
        let arabic = appLanguage == .arabic
        guard let ids = CoachLines.ids(for: english) else {
            // Arabic speaks only the recorded voice; anything else stays on screen.
            return arabic ? [] : [.speech(english)]
        }
        return ids.compactMap { voiceItem(id: $0, arabic: arabic) }
    }

    private func voiceItem(id: String, arabic: Bool) -> VoiceItem? {
        let name = (arabic ? "ar_" : "en_") + id
        if let url = ["m4a", "mp3"].lazy.compactMap({ Bundle.main.url(forResource: name, withExtension: $0) }).first {
            return .clip(url)
        }
        return CoachLines.byID[id].map { .speech(arabic ? $0.ar : $0.en) }
    }

    /// Says one of the short lines now (used for answers to voice commands).
    func sayLine(_ id: String, interrupting: Bool = false) {
        DispatchQueue.main.async {
            if interrupting { self.silenceNow() }
            if let item = self.voiceItem(id: id, arabic: self.appLanguage == .arabic) { self.enqueue(item) }
        }
    }

    /// Main thread only. Stops whatever is being said and forgets what was waiting.
    private func silenceNow() {
        currentItem = nil
        currentUtterance = nil
        watchdog?.cancel()
        watchdog = nil
        synthesizer.stopSpeaking(at: .immediate)
        clipPlayer?.stop()
        clipPlayer = nil
        voiceQueue.removeAll()
        isCurrentlySpeaking = false
    }

    /// Main thread only.
    private func enqueue(_ item: VoiceItem) {
        // Off means silent, also for the answers to voice commands. The screen still shows them.
        guard !isPaused, SettingKey.isOn(SettingKey.voiceCues, default: true) else { return }
        if voiceQueue.last == item { return }
        voiceQueue.append(item)
        if !isCurrentlySpeaking { playNext() }
    }

    /// The best installed voice: Saudi Arabic first for Arabic, then any Arabic.
    private static func bestVoice(arabic: Bool) -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        let wanted = arabic ? ["ar-SA", "ar"] : ["en-US", "en"]
        for prefix in wanted {
            if let best = voices.filter({ $0.language.hasPrefix(prefix) })
                .max(by: { $0.quality.rawValue < $1.quality.rawValue }) { return best }
        }
        return AVSpeechSynthesisVoice(language: arabic ? "ar-SA" : "en-US")
    }

    /// Main thread only.
    private func playNext() {
        guard !voiceQueue.isEmpty, !isWaitingForVoiceOver() else { isCurrentlySpeaking = false; return }
        let item = voiceQueue.removeFirst()
        currentItem = item
        CoachAudioSession.activate()
        isCurrentlySpeaking = true
        var expected: TimeInterval
        switch item {
        case .clip(let url):
            let player: AVAudioPlayer
            do { player = try AVAudioPlayer(contentsOf: url) } catch {
                CoachLog.audio.error("Couldn't open \(url.lastPathComponent, privacy: .public): \(error.localizedDescription, privacy: .public)")
                isCurrentlySpeaking = false
                playNext()
                return
            }
            player.delegate = self
            player.volume = 1
            player.enableRate = true
            player.rate = speechSpeed.recordingRate
            clipPlayer = player
            if !player.play() {
                CoachLog.audio.error("Recording \(url.lastPathComponent, privacy: .public) didn't start")
            } else {
                CoachLog.audio.info("Playing \(url.lastPathComponent, privacy: .public)")
            }
            expected = player.duration / Double(player.rate)
        case .speech(let text):
            expected = Double(text.count) * 0.12
            let utterance = AVSpeechUtterance(string: text)
            utterance.rate = switch speechSpeed { case .slow: 0.40; case .normal: 0.46; case .fast: 0.53 }
            utterance.postUtteranceDelay = 0.25
            utterance.voice = Self.bestVoice(arabic: appLanguage == .arabic)
            currentUtterance = utterance
            CoachLog.audio.info("Speaking: \(text, privacy: .public)")
            synthesizer.speak(utterance)
        }
        let check = DispatchWorkItem { [weak self] in
            guard let self, self.isCurrentlySpeaking else { return }
            CoachLog.audio.error("A line never finished; moving on")
            self.clipPlayer?.stop()
            self.synthesizer.stopSpeaking(at: .immediate)
            self.currentUtterance = nil
            self.itemFinished()
        }
        watchdog?.cancel()
        watchdog = check
        DispatchQueue.main.asyncAfter(deadline: .now() + expected + 3, execute: check)
    }

    private func distance3D(a: Landmark, b: Landmark) -> Double {
        let dx = Double(a.x - b.x)
        let dy = Double(a.y - b.y)
        let dz = Double(a.z - b.z)
        return sqrt(dx * dx + dy * dy + dz * dz)
    }

    private func calculate3DAngle(
        a: Landmark,
        b: Landmark,
        c: Landmark
    ) -> Double {
        let baX = Double(a.x - b.x)
        let baY = Double(a.y - b.y)
        let baZ = Double(a.z - b.z)

        let bcX = Double(c.x - b.x)
        let bcY = Double(c.y - b.y)
        let bcZ = Double(c.z - b.z)

        let dot = (baX * bcX) + (baY * bcY) + (baZ * bcZ)
        let magBA = sqrt((baX * baX) + (baY * baY) + (baZ * baZ))
        let magBC = sqrt((bcX * bcX) + (bcY * bcY) + (bcZ * bcZ))

        guard magBA > 0, magBC > 0 else { return 0 }
        let cosine = max(-1.0, min(1.0, dot / (magBA * magBC)))
        return acos(cosine) * (180.0 / .pi)
    }

    private func smooth(_ value: Double, history: inout [Double]) -> Double {
        history.append(value)
        if history.count > windowSize {
            history.removeFirst()
        }
        return history.reduce(0, +) / Double(history.count)
    }
}

