// Foundation: for NSAttributedString.
import Foundation
// AVFoundation: audio and speech, via AVSpeechSynthesizer and AVSpeechUtterance.
import AVFoundation

// Says a word, line or single sound aloud and returns when it has finished.
@MainActor
protocol SpeechSynthesisService: AnyObject {
    func speak(_ text: String, slowly: Bool) async
    func speakSound(_ text: String, ipa: String) async
    func stop()
}

// Uses the iPhone's built-in voice with the shared EchoVoice settings.
@MainActor
final class SystemSpeechSynthesisService: NSObject, SpeechSynthesisService, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private var currentUtterance: AVSpeechUtterance?
    private var waitingCaller: CheckedContinuation<Void, Never>?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, slowly: Bool) async {
        let utterance = AVSpeechUtterance(string: text)
        EchoVoice.apply(to: utterance, rate: slowly ? EchoVoice.slowRate : EchoVoice.normalRate)
        await say(utterance)
    }

    func speakSound(_ text: String, ipa: String) async {
        let ipaKey = NSAttributedString.Key(rawValue: AVSpeechSynthesisIPANotationAttribute)
        let sound = NSAttributedString(string: text, attributes: [ipaKey: ipa])
        let utterance = AVSpeechUtterance(attributedString: sound)
        EchoVoice.apply(to: utterance, rate: EchoVoice.slowRate)
        await say(utterance)
    }

    private func say(_ utterance: AVSpeechUtterance) async {
        stop()
        EchoAudioSession.activate()
        currentUtterance = utterance

        await withCheckedContinuation { continuation in
            waitingCaller = continuation
            synthesizer.speak(utterance)
        }
    }

    func stop() {
        currentUtterance = nil
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        resumeWaitingCaller()
    }

    private func finished(_ utterance: ObjectIdentifier) {
        guard let currentUtterance, ObjectIdentifier(currentUtterance) == utterance else { return }
        self.currentUtterance = nil
        resumeWaitingCaller()
    }

    private func resumeWaitingCaller() {
        waitingCaller?.resume()
        waitingCaller = nil
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finished(id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finished(id) }
    }
}

// Silent stand-in that just waits, for previews and tests.
@MainActor
final class DummySpeechSynthesisService: SpeechSynthesisService {
    func speak(_ text: String, slowly: Bool) async {
        try? await Task.sleep(for: .milliseconds(slowly ? 900 : 600))
    }

    func speakSound(_ text: String, ipa: String) async {
        try? await Task.sleep(for: .milliseconds(700))
    }

    func stop() {}
}
