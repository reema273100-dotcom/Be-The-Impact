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
            // Without this, iOS blocks vibration while the microphone is listening.
            try? session.setAllowHapticsAndSystemSoundsDuringRecording(true)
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
enum VoiceCommand: CaseIterable {
    case help, repeatLast, next, stop

    /// Whole phrases (any word order around them is fine), in English, Modern Standard
    /// Arabic and Saudi dialect, after simplifying the Arabic spelling.
    private static let phrases: [(VoiceCommand, [String])] = [
        (.stop, ["stop", "quit", "enough", "end practice", "i'm done", "im done",
                 "وقف", "وقفي", "توقف", "اوقف", "خلاص", "كفايه", "كفي", "بس خلاص", "انهي", "انهاء", "سكر", "اطلع"]),
        (.help, ["help", "help me", "idk", "dont know", "don't know", "do not know", "how do i", "how to", "what do i do",
                 "explain", "show me", "i'm lost", "confused",
                 "ساعدني", "ساعدوني", "مساعده", "ما اعرف", "مااعرف", "ماعرف", "لا اعرف", "ما ادري", "مادري", "مدري",
                 "مو عارف", "مو عارفه", "ما فهمت", "مافهمت", "مو فاهم", "مو فاهمه", "كيف", "اشرح", "اشرحي",
                 "وش اسوي", "ايش اسوي", "شو اسوي", "شلون", "علمني", "وريني"]),
        (.repeatLast, ["repeat", "again", "say again", "say that again", "what did you say", "pardon", "one more time",
                       "عيد", "عيدي", "اعد", "اعيد", "كرر", "كرري", "مره ثانيه", "مره ثاني", "مره ثانيه", "وش قلت",
                       "ايش قلت", "عيدها", "مره كمان"]),
        (.next, ["next", "skip", "next step", "move on",
                 "التالي", "التاليه", "اللي بعده", "اللي بعدها", "بعده", "بعدها", "تخطى", "تخطي", "كمل", "كملي",
                 "الخطوه الجايه", "الجاي", "الجايه"]),
    ]

    /// Word starts that count even when the recognizer spells the rest differently
    /// ("ساعدني", "ساعديني", "يساعدني" all start with or contain "ساعد").
    private static let roots: [(VoiceCommand, [String])] = [
        (.stop, ["stop", "وقف", "توقف", "خلاص", "كفاي"]),
        (.help, ["help", "ساعد", "مساعد"]),
        (.repeatLast, ["repeat", "كرر", "عيده", "عيدي"]),
        (.next, ["next", "skip", "تالي", "تخط"]),
    ]

    /// Every phrase, to tell the recognizer what to expect.
    static var allPhrases: [String] { phrases.flatMap { $0.1 } }

    static func match(_ transcript: String) -> VoiceCommand? {
        let words = normalize(transcript).split(separator: " ").map(String.init)
        guard !words.isEmpty else { return nil }
        // Look only at the newest words.
        let recent = Array(words.suffix(6))
        let joined = " " + recent.joined(separator: " ") + " "
        for (command, list) in phrases {
            for phrase in list where joined.contains(" " + normalize(phrase) + " ") {
                return command
            }
        }
        for (command, list) in roots {
            for word in recent where word.count >= 3 {
                for root in list where word.contains(normalize(root)) { return command }
            }
        }
        // One letter off ("سعدني", "ساعدنى") for Arabic words of five letters or more.
        // Not for English, where "step" is one letter from "stop".
        for (command, list) in phrases {
            for phrase in list where !phrase.contains(" ") && phrase.count >= 5 && !phrase.first!.isASCII {
                let target = normalize(phrase)
                if recent.contains(where: { abs($0.count - target.count) <= 1 && editDistance($0, target) <= 1 }) {
                    return command
                }
            }
        }
        return nil
    }

    static func normalize(_ text: String) -> String {
        var t = text.lowercased()
        let marks = CharacterSet(charactersIn: "\u{064B}\u{064C}\u{064D}\u{064E}\u{064F}\u{0650}\u{0651}\u{0652}\u{0640}\u{200F}\u{200E}")
        t = String(t.unicodeScalars.filter { !marks.contains($0) })
        for (from, to) in [("أ", "ا"), ("إ", "ا"), ("آ", "ا"), ("ة", "ه"), ("ى", "ي"), ("ؤ", "و"), ("ئ", "ي"), ("’", "'"),
                           ("?", " "), ("!", " "), (".", " "), (",", " "), ("،", " "), ("؟", " ")] {
            t = t.replacingOccurrences(of: from, with: to)
        }
        return t.split(separator: " ").joined(separator: " ")
    }

    private static func editDistance(_ a: String, _ b: String) -> Int {
        let a = Array(a), b = Array(b)
        var row = Array(0...b.count)
        for i in 1...max(a.count, 1) where !a.isEmpty {
            var previous = row[0]
            row[0] = i
            for j in 1...max(b.count, 1) where !b.isEmpty {
                let current = row[j]
                row[j] = min(row[j] + 1, row[j - 1] + 1, previous + (a[i - 1] == b[j - 1] ? 0 : 1))
                previous = current
            }
        }
        return row[b.count]
    }
}

/// Listens during practice and turns speech into a VoiceCommand. Uses Apple's speech
/// recognition, on the iPhone when the language allows it.
@MainActor
final class VoiceCommandListener: ObservableObject {
    enum State: Equatable { case off, listening, unavailable(String) }
    @Published private(set) var state: State = .off

    var onCommand: ((VoiceCommand) -> Void)?
    /// Called when the user clearly said something, but not a command.
    var onNotUnderstood: (() -> Void)?
    /// While the coach talks, what is heard may be the coach itself, so it never
    /// counts as "didn't catch that".
    var isCoachSpeaking: () -> Bool = { false }
    /// While the coach says the command words itself, nothing heard counts.
    var isCoachSayingCommands: () -> Bool = { false }
    private var lastNotUnderstoodAt = Date.distantPast
    private var silenceTimer: Timer?
    private var latestText = ""

    private var engine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var restartTimer: Timer?
    private var lastCommandAt = Date.distantPast
    private var running = false
    /// Which recognition task is the current one, so a cancelled one is ignored.
    private var taskID = 0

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
        taskID += 1
        // These hold on to the practice screen and its camera. Letting go here frees
        // them, so the next practice doesn't open on top of the last one.
        onCommand = nil
        onNotUnderstood = nil
        isCoachSpeaking = { false }
        isCoachSayingCommands = { false }
        restartTimer?.invalidate()
        restartTimer = nil
        silenceTimer?.invalidate()
        silenceTimer = nil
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

    private func beginListening(attempt: Int = 1) {
        guard running else { return }
        guard let recognizer, recognizer.isAvailable else {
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
        // Right after another practice the microphone may not be ready and reports 0 Hz.
        // Installing a tap with that format crashes the app, so try again shortly. If it
        // never gets ready, practice goes on without voice commands.
        guard format.sampleRate > 0, format.channelCount > 0 else {
            CoachLog.audio.error("Microphone not ready, attempt \(attempt, privacy: .public)")
            engine = AVAudioEngine()
            guard attempt < 6 else {
                state = .unavailable("Microphone unavailable")
                return
            }
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(500))
                self?.beginListening(attempt: attempt + 1)
            }
            return
        }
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
        taskID += 1
        let id = taskID
        task?.cancel()
        request?.endAudio()
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        request.taskHint = .unspecified
        request.contextualStrings = VoiceCommand.allPhrases
        request.addsPunctuation = false
        self.request = request
        latestText = ""
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            // Every guess, not only the best: "ساعدني" is often the second guess.
            let guesses = result?.transcriptions.map(\.formattedString) ?? []
            let failed = error != nil || (result?.isFinal ?? false)
            if let error { CoachLog.audio.debug("Recognition ended: \(error.localizedDescription, privacy: .public)") }
            Task { @MainActor in
                // Cancelling a task also reports an error. Without this check, that error
                // would restart the new task, which cancels it, and so on without end.
                guard let self, id == self.taskID else { return }
                if !guesses.isEmpty { self.heard(guesses) }
                guard failed else { return }
                try? await Task.sleep(for: .milliseconds(300))
                if self.running, id == self.taskID { self.startTask() }
            }
        }
        restartTimer?.invalidate()
        restartTimer = Timer.scheduledTimer(withTimeInterval: 45, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.startTask() }
        }
    }

    private func heard(_ guesses: [String]) {
        CoachLog.audio.debug("Heard: \(guesses.joined(separator: " | "), privacy: .public)")
        guard Date().timeIntervalSince(lastCommandAt) > 1.5 else { return }
        if isCoachSayingCommands() { return }
        if let command = guesses.lazy.compactMap(VoiceCommand.match).first {
            lastCommandAt = Date()
            silenceTimer?.invalidate()
            startTask()  // forget what was heard, so the same words don't fire twice
            onCommand?(command)
            return
        }
        // Not a command: if the user stops talking and it wasn't the coach, say so once.
        latestText = guesses.first ?? ""
        let coachTalking = isCoachSpeaking()
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: 1.2, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.finishedTalking(coachWasTalking: coachTalking) }
        }
    }

    private func finishedTalking(coachWasTalking: Bool) {
        let words = latestText.split(separator: " ").count
        guard running, !coachWasTalking, !isCoachSpeaking(), (1...6).contains(words),
              Date().timeIntervalSince(lastNotUnderstoodAt) > 20 else { return }
        lastNotUnderstoodAt = Date()
        CoachLog.audio.info("Not a command: \(self.latestText, privacy: .public)")
        startTask()
        onNotUnderstood?()
    }
}

#if DEBUG
/// Test aid: launch with `-voiceTest <folder>` to run every audio file in that folder
/// through the same recognizer and matching as practice, and log what it heard.
enum VoiceCommandFileTest {
    static func runIfAsked() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "-voiceTest"), i + 1 < args.count else { return }
        let folder = URL(fileURLWithPath: args[i + 1])
        let language = args.contains("-voiceTestEnglish") ? "en-US" : "ar-SA"
        SFSpeechRecognizer.requestAuthorization { status in
            guard status == .authorized, let recognizer = SFSpeechRecognizer(locale: Locale(identifier: language)) else {
                CoachLog.audio.error("VOICETEST no speech permission")
                return
            }
            let files = ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [])
                .filter { ["aiff", "wav", "m4a", "mp3", "caf"].contains($0.pathExtension) }
                .sorted { $0.lastPathComponent < $1.lastPathComponent }
            run(files[...], recognizer)
        }
    }

    private static func run(_ files: ArraySlice<URL>, _ recognizer: SFSpeechRecognizer) {
        guard let file = files.first else { CoachLog.audio.info("VOICETEST done"); return }
        let request = SFSpeechURLRecognitionRequest(url: file)
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        if !CommandLine.arguments.contains("-noHints") { request.contextualStrings = VoiceCommand.allPhrases }
        request.taskHint = .unspecified
        var reported = false
        recognizer.recognitionTask(with: request) { result, error in
            guard !reported, error != nil || result?.isFinal == true else { return }
            reported = true
            let guesses = result?.transcriptions.map(\.formattedString) ?? []
            let command = guesses.lazy.compactMap(VoiceCommand.match).first
            CoachLog.audio.info("VOICETEST \(file.lastPathComponent, privacy: .public) => \(command.map { "\($0)" } ?? "none", privacy: .public) | \(guesses.prefix(3).joined(separator: " / "), privacy: .public) \(error?.localizedDescription ?? "", privacy: .public)")
            run(files.dropFirst(), recognizer)
        }
    }
}
#endif
