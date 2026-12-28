import AVFoundation
import Combine
import os
import Speech

enum CoachLog {
    static let audio = Logger(subsystem: "com.reema.Be-The-Impact", category: "audio")
}

/// One audio setup for practice: the speaker stays loud, and the microphone can listen
/// while the coach talks (echo cancellation keeps it from hearing the coach).
enum CoachAudioSession {
    static func activate() {
        let session = AVAudioSession.sharedInstance()
        do {
            if session.category != .playAndRecord {
                try session.setCategory(.playAndRecord, mode: .default,
                                        options: [.defaultToSpeaker, .allowBluetoothA2DP, .duckOthers])
            }
            try session.setActive(true)
        } catch {
            CoachLog.audio.error("Audio session failed: \(error.localizedDescription, privacy: .public)")
        }
        // Keep the coach on the loud speaker, not the earpiece.
        if session.currentRoute.outputs.contains(where: { $0.portType == .builtInReceiver }) {
            try? session.overrideOutputAudioPort(.speaker)
        }
    }
}

/// What the user can say during practice.
enum VoiceCommand {
    case help, repeatLast, next, stop

    /// Many ways of saying each one, in English, Modern Standard Arabic and Saudi dialect.
    /// Matched as whole words (or word pairs) after simplifying the Arabic spelling.
    private static let phrases: [(VoiceCommand, [String])] = [
        (.stop, ["stop", "quit", "enough", "end practice",
                 "وقف", "توقف", "اوقف", "خلاص", "كفايه", "كفي", "بس خلاص", "انهي", "انهاء", "سكر"]),
        (.help, ["help", "idk", "dont know", "don't know", "how do i", "how to", "what do i do", "explain", "show me",
                 "ساعد", "ساعدني", "مساعده", "ما اعرف", "مااعرف", "لا اعرف", "مو عارف", "مو عارفه", "ما فهمت",
                 "مو فاهم", "مو فاهمه", "كيف", "اشرح", "وش اسوي", "ايش اسوي", "شلون"]),
        (.repeatLast, ["repeat", "again", "say again", "say that again", "what did you say", "pardon",
                       "عيد", "اعد", "كرر", "مره ثانيه", "مره ثاني", "وش قلت", "ايش قلت", "عيدها"]),
        (.next, ["next", "skip", "التالي", "التاليه", "اللي بعده", "بعده", "بعدها", "تخطى", "تخطي", "كمل"]),
    ]

    static func match(_ transcript: String) -> VoiceCommand? {
        let words = normalize(transcript).split(separator: " ").map(String.init)
        guard !words.isEmpty else { return nil }
        // Look only at the last few words, the newest thing said.
        let recent = words.suffix(5)
        let joined = " " + recent.joined(separator: " ") + " "
        for (command, list) in phrases {
            for phrase in list where joined.contains(" " + normalize(phrase) + " ") {
                return command
            }
        }
        return nil
    }

    static func normalize(_ text: String) -> String {
        var t = text.lowercased()
        let marks = CharacterSet(charactersIn: "\u{064B}\u{064C}\u{064D}\u{064E}\u{064F}\u{0650}\u{0651}\u{0652}\u{0640}")
        t = String(t.unicodeScalars.filter { !marks.contains($0) })
        for (from, to) in [("أ", "ا"), ("إ", "ا"), ("آ", "ا"), ("ة", "ه"), ("ى", "ي"), ("’", "'"),
                           ("?", " "), ("!", " "), (".", " "), (",", " "), ("،", " "), ("؟", " ")] {
            t = t.replacingOccurrences(of: from, with: to)
        }
        return t.split(separator: " ").joined(separator: " ")
    }
}

/// Listens during practice and turns speech into a VoiceCommand. Uses Apple's speech
/// recognition, on the iPhone when the language allows it.
@MainActor
final class VoiceCommandListener: ObservableObject {
    enum State: Equatable { case off, listening, unavailable(String) }
    @Published private(set) var state: State = .off

    var onCommand: ((VoiceCommand) -> Void)?

    private let engine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var restartTimer: Timer?
    private var lastCommandAt = Date.distantPast
    private var running = false

    func start(language: CoachLanguage) {
        guard !running else { return }
        running = true
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: language == .arabic ? "ar-SA" : "en-US"))
        SFSpeechRecognizer.requestAuthorization { status in
            Task { @MainActor in
                guard status == .authorized else {
                    self.state = .unavailable(language == .arabic ? "الأوامر الصوتية غير مفعّلة" : "Voice commands are off")
                    return
                }
                AVAudioApplication.requestRecordPermission { granted in
                    Task { @MainActor in
                        if granted { self.beginListening() } else {
                            self.state = .unavailable(language == .arabic ? "الميكروفون غير مفعّل" : "Microphone is off")
                        }
                    }
                }
            }
        }
    }

    func stop() {
        running = false
        restartTimer?.invalidate()
        restartTimer = nil
        task?.cancel()
        task = nil
        request?.endAudio()
        request = nil
        if engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        state = .off
    }

    private func beginListening() {
        guard running, let recognizer, recognizer.isAvailable else {
            state = .unavailable("Speech recognition unavailable")
            return
        }
        CoachAudioSession.activate()
        let input = engine.inputNode
        // Echo cancellation, so the coach's own voice is not taken as a command, without
        // turning the coach's own voice down (iOS lowers other sound by default).
        do {
            try input.setVoiceProcessingEnabled(true)
            input.voiceProcessingOtherAudioDuckingConfiguration =
                .init(enableAdvancedDucking: false, duckingLevel: .min)
        } catch {
            CoachLog.audio.error("Echo cancellation unavailable: \(error.localizedDescription, privacy: .public)")
        }
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }
        engine.prepare()
        do { try engine.start() } catch {
            CoachLog.audio.error("Microphone didn't start: \(error.localizedDescription, privacy: .public)")
            input.removeTap(onBus: 0)
            state = .unavailable("Microphone unavailable")
            return
        }
        CoachLog.audio.info("Listening for commands")
        startTask()
        state = .listening
    }

    /// Recognition tasks are limited to about a minute, so start a fresh one often.
    private func startTask() {
        guard running, let recognizer else { return }
        task?.cancel()
        request?.endAudio()
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        request.taskHint = .confirmation
        self.request = request
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            let text = result?.bestTranscription.formattedString
            let failed = error != nil || (result?.isFinal ?? false)
            Task { @MainActor in
                guard let self else { return }
                if let text { self.heard(text) }
                if failed, self.running { self.startTask() }
            }
        }
        restartTimer?.invalidate()
        restartTimer = Timer.scheduledTimer(withTimeInterval: 45, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.startTask() }
        }
    }

    private func heard(_ text: String) {
        CoachLog.audio.debug("Heard: \(text, privacy: .public)")
        guard let command = VoiceCommand.match(text),
              Date().timeIntervalSince(lastCommandAt) > 1.5 else { return }
        lastCommandAt = Date()
        startTask()  // forget what was heard, so the same words don't fire twice
        onCommand?(command)
    }
}
