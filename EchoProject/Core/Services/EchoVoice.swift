// AVFoundation: audio and speech, via AVSpeechUtterance and AVSpeechSynthesisVoice.
import AVFoundation

// The one voice setup for all speech in the app: language, rate, pitch and volume.
nonisolated enum EchoVoice {
    static let language = "en-US"
    static let normalRate: Float = 0.42
    static let slowRate: Float = 0.3
    static let pitch: Float = 1.0
    static let volume: Float = 1.0

    static var voice: AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: language)
    }

    static func apply(to utterance: AVSpeechUtterance, rate: Float = normalRate) {
        utterance.voice = voice
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.volume = volume
    }
}
