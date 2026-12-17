// Foundation: for NotificationCenter and Locale.
import Foundation
// AVFoundation: audio and speech, via AVAudioSession, AVAudioEngine, AVAudioPCMBuffer and AVAudioApplication.
import AVFoundation
// Speech: on-device speech recognition via SFSpeechRecognizer and SFSpeechAudioBufferRecognitionRequest.
import Speech

// Why live listening could not start.
enum ReadAloudFailure: Equatable {
    case noMicrophone
    case recognizerUnavailable
    case audioFailed
}

// Why live listening stopped.
enum ReadAloudStop: Equatable {
    case recognizerEnded
    case interrupted
    case failed
}

// One recognised word plus the alternatives the recogniser considered.
struct HeardWord: Equatable {
    let options: [String]

    static func words(in text: String) -> [HeardWord] {
        PronunciationScorer.words(in: text).map { HeardWord(options: [$0]) }
    }

    func matches(_ expected: String) -> Bool {
        !expected.isEmpty && options.contains(expected)
    }
}

// A short pause or a long silence while the child reads.
enum ReadAloudQuiet: Equatable {
    case pause
    case long
}

// Listens live while the child reads a passage aloud (Sentences).
@MainActor
protocol ReadAloudService: AnyObject {
    var isListening: Bool { get }
    func requestPermission() async -> Bool
    func start(
        expecting text: String,
        onHeard: @escaping ([HeardWord]) -> Void,
        onQuiet: @escaping (ReadAloudQuiet) -> Void,
        onStopped: @escaping (ReadAloudStop) -> Void
    ) -> ReadAloudFailure?
    func finish()
    func stop()
}

// Streams the microphone into on-device speech recognition and reports words and silences.
@MainActor
final class LiveReadAloudService: ReadAloudService {
    private(set) var isListening = false

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var engine: AVAudioEngine?
    private var hasTap = false
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var session = 0
    private var onHeard: (([HeardWord]) -> Void)?
    private var onQuiet: ((ReadAloudQuiet) -> Void)?
    private var onStopped: ((ReadAloudStop) -> Void)?
    private var interruptionObserver: (any NSObjectProtocol)?
    private var audioObservers: [any NSObjectProtocol] = []

    private static let pauseLength: Duration = .milliseconds(600)
    private static let silenceLength: Duration = .seconds(3)
    private static let finalResultWait: Duration = .milliseconds(1500)
    private var hasReportedPause = false
    private var noiseFloor: Float = -60
    private var lastSpeech: ContinuousClock.Instant?
    private var isSpeaking = false

    private var onDeviceFailed = false
    private var usesOnDevice = false
    private var heardThisSession = false
    private var expectedText = ""

    init() {
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard raw == AVAudioSession.InterruptionType.began.rawValue else { return }
            MainActor.assumeIsolated { self?.endListening(.interrupted) }
        }
    }

    func requestPermission() async -> Bool {
        guard await AVAudioApplication.requestRecordPermission() else {
            print("[Echo reading] Microphone permission refused.")
            return false
        }
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            return true
        case .denied, .restricted:
            print("[Echo reading] Speech recognition permission refused.")
            return false
        default:
            return await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { @Sendable status in
                    continuation.resume(returning: status == .authorized)
                }
            }
        }
    }

    func start(
        expecting text: String,
        onHeard: @escaping ([HeardWord]) -> Void,
        onQuiet: @escaping (ReadAloudQuiet) -> Void,
        onStopped: @escaping (ReadAloudStop) -> Void
    ) -> ReadAloudFailure? {
        stop()
        guard let recognizer, recognizer.isAvailable else {
            print("[Echo reading] The speech recogniser is not available.")
            return .recognizerUnavailable
        }
        guard EchoAudioSession.activate() else { return .audioFailed }

        guard AVAudioSession.sharedInstance().isInputAvailable else {
            print("[Echo reading] No microphone: the audio session has no input.")
            return .noMicrophone
        }

        let engine = self.engine ?? AVAudioEngine()
        if self.engine == nil { observeAudioChanges(of: engine) }
        self.engine = engine
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            print("[Echo reading] No microphone: input format is \(format).")
            return .noMicrophone
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.taskHint = .dictation
        request.contextualStrings = Array(Set(PronunciationScorer.words(in: text))) + [text]
        usesOnDevice = recognizer.supportsOnDeviceRecognition && !onDeviceFailed
        request.requiresOnDeviceRecognition = usesOnDevice
        expectedText = text
        heardThisSession = false

        self.session += 1
        let thisSession = self.session
        let level: @Sendable (Float) -> Void = { [weak self] decibels in
            let service = self
            Task { @MainActor in service?.receiveLevel(decibels, session: thisSession) }
        }
        input.installTap(onBus: 0, bufferSize: 1024, format: format, block: Self.tap(feeding: request, level: level))
        hasTap = true
        engine.prepare()
        do {
            try engine.start()
        } catch {
            print("[Echo reading] The microphone did not start: \(error)")
            stop()
            return .audioFailed
        }

        self.onHeard = onHeard
        self.onQuiet = onQuiet
        self.onStopped = onStopped
        noiseFloor = -60
        lastSpeech = nil
        isSpeaking = false
        hasReportedPause = false
        let deliver: @Sendable ([[String]]?, ReadAloudStop?) -> Void = { [weak self] segments, ended in
            let service = self
            Task { @MainActor in
                service?.receive(segments, ended: ended, session: thisSession)
            }
        }
        task = recognizer.recognitionTask(with: request, resultHandler: Self.handler(deliver))
        self.request = request
        isListening = true
        print("[Echo reading] Listening at \(Int(format.sampleRate)) Hz (on device: \(request.requiresOnDeviceRecognition)).")
        return nil
    }

    private func receive(_ segments: [[String]]?, ended: ReadAloudStop?, session thisSession: Int) {
        guard session == thisSession else { return }
        if let segments {
            let heard = segments.flatMap { Self.heardWords(from: $0) }
            if !heard.isEmpty {
                heardThisSession = true
                onHeard?(heard)
            }
        }
        if let ended { endListening(ended) }
    }

    private func receiveLevel(_ decibels: Float, session thisSession: Int) {
        guard session == thisSession, isListening else { return }
        if decibels < noiseFloor {
            noiseFloor = decibels
        } else {
            noiseFloor += (decibels - noiseFloor) * 0.002
        }
        let now = ContinuousClock.now
        if decibels > max(noiseFloor + 12, -55) {
            lastSpeech = now
            isSpeaking = true
            hasReportedPause = false
        } else if isSpeaking, let lastSpeech {
            let quiet = now - lastSpeech
            if quiet >= Self.silenceLength {
                isSpeaking = false
                onQuiet?(.long)
            } else if quiet >= Self.pauseLength, !hasReportedPause {
                hasReportedPause = true
                onQuiet?(.pause)
            }
        }
    }

    func finish() {
        guard isListening else { return }
        if let engine {
            if engine.isRunning { engine.stop() }
            if hasTap { engine.inputNode.removeTap(onBus: 0) }
        }
        hasTap = false
        onQuiet = nil
        request?.endAudio()
        let thisSession = session
        Task { [weak self] in
            try? await Task.sleep(for: Self.finalResultWait)
            guard let self, self.session == thisSession else { return }
            print("[Echo reading] No final result after finishing; ending with what was heard.")
            self.endListening(.recognizerEnded)
        }
    }

    private func observeAudioChanges(of engine: AVAudioEngine) {
        let center = NotificationCenter.default
        audioObservers.append(center.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.engine?.isRunning == false else { return }
                print("[Echo reading] The audio route changed; listening stopped.")
                self.endListening(.interrupted)
            }
        })
        audioObservers.append(center.addObserver(
            forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                print("[Echo reading] The audio system restarted; listening stopped.")
                self?.endListening(.interrupted)
            }
        })
    }

    private func endListening(_ reason: ReadAloudStop) {
        guard isListening else { return }
        let stopped = onStopped
        if reason == .failed, usesOnDevice, !heardThisSession,
           let heard = onHeard, let quiet = onQuiet, let stopped {
            print("[Echo reading] On-device recognition failed; listening again with Apple's server recogniser.")
            onDeviceFailed = true
            if start(expecting: expectedText, onHeard: heard, onQuiet: quiet, onStopped: stopped) == nil { return }
            stopped(reason)
            return
        }
        stop()
        stopped?(reason)
    }

    func stop() {
        session += 1
        onHeard = nil
        onQuiet = nil
        onStopped = nil
        if let engine {
            if engine.isRunning { engine.stop() }
            if hasTap { engine.inputNode.removeTap(onBus: 0) }
        }
        hasTap = false
        request?.endAudio()
        task?.cancel()
        request = nil
        task = nil
        isListening = false
    }

    private static func heardWords(from segment: [String]) -> [HeardWord] {
        guard let best = segment.first else { return [] }
        let bestWords = PronunciationScorer.words(in: best)
        guard bestWords.count == 1 else { return bestWords.map { HeardWord(options: [$0]) } }
        let alternatives = segment.dropFirst()
            .map(PronunciationScorer.words(in:))
            .filter { $0.count == 1 }
            .map { $0[0] }
        var options = bestWords
        for word in alternatives where !options.contains(word) { options.append(word) }
        return [HeardWord(options: options)]
    }

    private nonisolated static func tap(
        feeding request: SFSpeechAudioBufferRecognitionRequest,
        level: @escaping @Sendable (Float) -> Void
    ) -> AVAudioNodeTapBlock {
        { buffer, _ in
            request.append(buffer)
            level(decibels(of: buffer))
        }
    }

    private nonisolated static func decibels(of buffer: AVAudioPCMBuffer) -> Float {
        guard let samples = buffer.floatChannelData?[0], buffer.frameLength > 0 else { return -100 }
        let count = Int(buffer.frameLength)
        var sum: Float = 0
        for index in 0..<count { sum += samples[index] * samples[index] }
        let rms = (sum / Float(count)).squareRoot()
        return max(20 * log10(max(rms, 1e-7)), -100)
    }

    private nonisolated static func handler(
        _ deliver: @escaping @Sendable ([[String]]?, ReadAloudStop?) -> Void
    ) -> (SFSpeechRecognitionResult?, (any Error)?) -> Void {
        { result, error in
            let text = result?.bestTranscription.segments.map { [$0.substring] + $0.alternativeSubstrings }
            if let error = error as NSError? {
                print("[Echo reading] Recognition ended: \(error.domain) \(error.code) \(error.localizedDescription)")
            }
            let ended: ReadAloudStop?
            if let error = error as NSError? {
                ended = error.code == 1110 ? .recognizerEnded : .failed
            } else {
                ended = result?.isFinal == true ? .recognizerEnded : nil
            }
            deliver(text, ended)
        }
    }
}

// Pretend reader that "hears" one word every half second, for previews.
@MainActor
final class DummyReadAloudService: ReadAloudService {
    var allowsMicrophone = true
    private(set) var isListening = false
    private let wordInterval: Duration
    private var reading: Task<Void, Never>?
    private var onStopped: ((ReadAloudStop) -> Void)?

    init(wordInterval: Duration = .milliseconds(450)) {
        self.wordInterval = wordInterval
    }

    func requestPermission() async -> Bool { allowsMicrophone }

    func start(
        expecting text: String,
        onHeard: @escaping ([HeardWord]) -> Void,
        onQuiet: @escaping (ReadAloudQuiet) -> Void,
        onStopped: @escaping (ReadAloudStop) -> Void
    ) -> ReadAloudFailure? {
        stop()
        isListening = true
        self.onStopped = onStopped
        let words = text.split(separator: " ").map(String.init)
        let interval = wordInterval
        reading = Task {
            var heard: [String] = []
            for word in words {
                try? await Task.sleep(for: interval)
                guard !Task.isCancelled else { return }
                heard.append(word)
                onHeard(HeardWord.words(in: heard.joined(separator: " ")))
            }
        }
        return nil
    }

    func finish() {
        let stopped = onStopped
        stop()
        stopped?(.recognizerEnded)
    }

    func stop() {
        reading?.cancel()
        reading = nil
        onStopped = nil
        isListening = false
    }
}
