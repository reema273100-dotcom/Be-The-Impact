import AVFoundation

/// Speaks as the coach, using the voices installed on the iPhone.
final class CoachVoice {
    private let synthesizer = AVSpeechSynthesizer()

    private var samplePlayer: AVAudioPlayer?

    /// Plays the coach as the user hears it in practice: the recording in Arabic, the
    /// iPhone voice in English.
    func playSample(language: CoachLanguage, speed: SpeakingSpeed) {
        stop()
        if language == .arabic,
           let url = Bundle.main.url(forResource: "ar_done", withExtension: "m4a"),
           let player = try? AVAudioPlayer(contentsOf: url) {
            try? AVAudioSession.sharedInstance().setCategory(.playback, options: .duckOthers)
            player.enableRate = true
            player.rate = speed.recordingRate
            samplePlayer = player
            player.play()
            return
        }
        let sample = switch language {
        case .arabic: "أحسنت! خلصت الحركة"
        case .english: "Well done! You finished the move"
        }
        speak(sample, slot: 0, language: language, speed: speed)
    }

    func speak(_ text: String, slot: Int, language: CoachLanguage, speed: SpeakingSpeed) {
        // .playback keeps the coach audible when the silent switch is on.
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .duckOthers)

        let voices = Self.voices(for: language)
        let utterance = AVSpeechUtterance(string: text)
        if slot < voices.count {
            utterance.voice = voices[slot]
        } else {
            // Many iPhones have one Arabic voice, so make the second one deeper.
            utterance.voice = voices.first ?? AVSpeechSynthesisVoice(language: language.rawValue)
            utterance.pitchMultiplier = 0.75
        }
        utterance.rate = switch speed {
        case .slow: 0.4
        case .normal: AVSpeechUtteranceDefaultSpeechRate
        case .fast: 0.57
        }
        synthesizer.stopSpeaking(at: .immediate)
        synthesizer.speak(utterance)
    }

    func stop() {
        samplePlayer?.stop()
        samplePlayer = nil
        synthesizer.stopSpeaking(at: .immediate)
    }

    /// Best quality first, without the novelty voices.
    private static func voices(for language: CoachLanguage) -> [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix(language.rawValue) && !$0.voiceTraits.contains(.isNoveltyVoice) }
            .sorted { ($0.quality.rawValue, $1.identifier) > ($1.quality.rawValue, $0.identifier) }
    }
}
