import AVFoundation

/// The one voice the whole app speaks with: the Words voice (US English system voice,
/// a child-friendly pace, normal pitch and full volume).
///
/// Every spoken line goes through here: words, sounds, sentences, the shopkeeper, the
/// sound friends and the stories. Change a value here to change it everywhere.
/// Recorded sounds (animals, instruments, the doorbell) are not speech and don't use it.
nonisolated enum EchoVoice {
    static let language = "en-US"
    /// `AVSpeechUtterance.rate`, where 0.5 is the system default; children need it slower.
    static let normalRate: Float = 0.42
    /// For saying a word or a sound slowly and clearly.
    static let slowRate: Float = 0.3
    static let pitch: Float = 1.0
    static let volume: Float = 1.0

    static var voice: AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: language)
    }

    /// Gives an utterance the app's voice, pitch and volume, at the given rate.
    static func apply(to utterance: AVSpeechUtterance, rate: Float = normalRate) {
        utterance.voice = voice
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.volume = volume
    }
}
