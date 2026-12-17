// Foundation: for URL and Locale.
import Foundation
// AVFoundation: audio and speech, via AVAudioFile, AVAudioEngine and AVAudioPCMBuffer.
import AVFoundation
// Speech: on-device speech recognition via SFSpeechRecognizer, SFSpeechAudioBufferRecognitionRequest, SpeechAnalyzer, SpeechTranscriber and AssetInventory.
import Speech

// Turns the child's speech into text; deciding if it is right is up to each ViewModel.
@MainActor
protocol SpeechRecognitionService: AnyObject {
    func requestPermission() async -> Bool
    func prepare() async -> Bool
    func transcribe(_ recording: RecordingResult, expecting: [String]) async -> String
    func startListening(expecting: [String], onHeard: @escaping @MainActor (String) -> Void)
    func stopListening()
}

// On-device speech recognition: live captions while recording and a full transcript afterwards.
@MainActor
final class LiveSpeechRecognitionService: SpeechRecognitionService {
    private var transcriberLocale: Locale?
    private var dictationLocale: Locale?

    enum RecognitionError: Error {
        case couldNotReadRecording
        case couldNotConvertAudio
    }

    private static let fallbackFormat = AVAudioFormat(
        commonFormat: .pcmFormatInt16, sampleRate: 16_000, channels: 1, interleaved: true
    )

    func requestPermission() async -> Bool {
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            return true
        case .denied, .restricted:
            return false
        default:
            return await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { @Sendable status in
                    continuation.resume(returning: status == .authorized)
                }
            }
        }
    }

    private let legacyRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var isPrepared = false

    func prepare() async -> Bool {
        if isPrepared { return true }
        defer { isPrepared = true }
        let english = Locale(identifier: "en-US")

        if let locale = await SpeechTranscriber.supportedLocale(equivalentTo: english) {
            let module = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
            if await install(module, name: "SpeechTranscriber") { transcriberLocale = locale }
        } else {
            print("[Echo speech] SpeechTranscriber does not support English on this device.")
        }

        if let locale = await DictationTranscriber.supportedLocale(equivalentTo: english) {
            let module = DictationTranscriber(locale: locale, preset: .shortDictation)
            if await install(module, name: "DictationTranscriber") { dictationLocale = locale }
        } else {
            print("[Echo speech] DictationTranscriber does not support English on this device.")
        }

        let legacyAvailable = legacyRecognizer?.isAvailable == true
        let ready = transcriberLocale != nil || dictationLocale != nil || legacyAvailable
        print("[Echo speech] Ready: \(ready) (SpeechTranscriber: \(transcriberLocale != nil), DictationTranscriber: \(dictationLocale != nil), SFSpeechRecognizer: \(legacyAvailable))")
        return ready
    }

    private func install(_ module: any SpeechModule, name: String) async -> Bool {
        do {
            if let download = try await AssetInventory.assetInstallationRequest(supporting: [module]) {
                print("[Echo speech] Downloading the \(name) model…")
                try await download.downloadAndInstall()
            }
            return true
        } catch {
            print("[Echo speech] Could not install the \(name) model: \(error)")
            return false
        }
    }

    func transcribe(_ recording: RecordingResult, expecting: [String]) async -> String {
        guard let fileName = recording.fileName else {
            print("[Echo speech] No recording file to transcribe.")
            return ""
        }
        guard await prepare() else { return "" }
        let url = RecordingFiles.url(for: fileName)

        if let locale = transcriberLocale {
            let transcriber = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
            let text = await run(url, module: transcriber, name: "SpeechTranscriber") {
                var final = ""
                var latest = ""
                for try await result in transcriber.results {
                    let piece = String(result.text.characters)
                    if result.isFinal { final += piece + " " } else { latest = piece }
                }
                return final.isEmpty ? latest : final
            }
            if !text.isEmpty {
                print("[Echo speech] Heard: \"\(text)\" (expected \(expecting))")
                return text
            }
        }

        if let locale = dictationLocale {
            let dictation = DictationTranscriber(locale: locale, preset: .shortDictation)
            let text = await run(url, module: dictation, name: "DictationTranscriber") {
                var final = ""
                var latest = ""
                for try await result in dictation.results {
                    let piece = String(result.text.characters)
                    if result.isFinal { final += piece + " " } else { latest = piece }
                }
                return final.isEmpty ? latest : final
            }
            print("[Echo speech] Heard: \"\(text)\" (expected \(expecting))")
            return text
        }

        print("[Echo speech] Heard nothing (expected \(expecting))")
        return ""
    }

    private func run(
        _ url: URL,
        module: any SpeechModule,
        name: String,
        collectResults: @escaping () async throws -> String
    ) async -> String {
        do {
            guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [module])
                    ?? Self.fallbackFormat else {
                throw RecognitionError.couldNotConvertAudio
            }
            let analyzer = SpeechAnalyzer(modules: [module])
            try await analyzer.prepareToAnalyze(in: format)

            let audio = try Self.readAudio(from: url, convertedTo: format)
            print("[Echo speech] \(name): \(audio.frameLength) frames at \(Int(format.sampleRate)) Hz")

            let collector = Task { try await collectResults() }
            await Task.yield()

            let (input, continuation) = AsyncStream.makeStream(of: AnalyzerInput.self)
            try await analyzer.start(inputSequence: input)
            continuation.yield(AnalyzerInput(buffer: audio))
            continuation.finish()
            try await analyzer.finalizeAndFinishThroughEndOfInput()

            return try await collector.value.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            print("[Echo speech] \(name) failed: \(error)")
            return ""
        }
    }

    private static func readAudio(from url: URL, convertedTo format: AVAudioFormat) throws -> AVAudioPCMBuffer {
        let file = try AVAudioFile(forReading: url)
        let sourceFormat = file.processingFormat
        guard let source = AVAudioPCMBuffer(pcmFormat: sourceFormat, frameCapacity: AVAudioFrameCount(file.length)) else {
            throw RecognitionError.couldNotReadRecording
        }
        try file.read(into: source)

        if sourceFormat == format { return source }

        guard let converter = AVAudioConverter(from: sourceFormat, to: format) else {
            throw RecognitionError.couldNotConvertAudio
        }
        let ratio = format.sampleRate / sourceFormat.sampleRate
        let capacity = AVAudioFrameCount(Double(source.frameLength) * ratio) + 1_024
        guard let converted = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: capacity) else {
            throw RecognitionError.couldNotConvertAudio
        }

        var handedOver = false
        var conversionError: NSError?
        let status = converter.convert(to: converted, error: &conversionError) { _, inputStatus in
            if handedOver {
                inputStatus.pointee = .endOfStream
                return nil
            }
            handedOver = true
            inputStatus.pointee = .haveData
            return source
        }
        if status == .error {
            if let conversionError { throw conversionError }
            throw RecognitionError.couldNotConvertAudio
        }
        return converted
    }

    private let liveEngine = AVAudioEngine()
    private var liveRequest: SFSpeechAudioBufferRecognitionRequest?
    private var liveTask: SFSpeechRecognitionTask?
    private var liveOnDeviceFailed = false
    private var liveSession = 0

    func startListening(expecting: [String], onHeard: @escaping @MainActor (String) -> Void) {
        stopListening()
        liveSession += 1
        let thisSession = liveSession
        guard let recognizer = legacyRecognizer, recognizer.isAvailable else {
            print("[Echo speech] Live captions are not available.")
            return
        }
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.contextualStrings = expecting
        let onDevice = recognizer.supportsOnDeviceRecognition && !liveOnDeviceFailed
        request.requiresOnDeviceRecognition = onDevice

        let input = liveEngine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            print("[Echo speech] Live captions: no microphone input format.")
            return
        }
        input.installTap(onBus: 0, bufferSize: 1_024, format: format) { @Sendable buffer, _ in
            request.append(buffer)
        }
        liveEngine.prepare()
        do {
            try liveEngine.start()
        } catch {
            print("[Echo speech] Live captions could not start: \(error)")
            input.removeTap(onBus: 0)
            return
        }

        liveRequest = request
        let deliver: @Sendable (String?, Int?) -> Void = { [weak self] text, errorCode in
            let service = self
            Task { @MainActor in
                service?.receiveLive(text, errorCode: errorCode, session: thisSession, onDevice: onDevice,
                                     expecting: expecting, onHeard: onHeard)
            }
        }
        liveTask = recognizer.recognitionTask(with: request, resultHandler: Self.liveHandler(deliver))
    }

    private var liveHeardSomething = false

    private func receiveLive(_ text: String?, errorCode: Int?, session thisSession: Int, onDevice: Bool,
                             expecting: [String], onHeard: @escaping @MainActor (String) -> Void) {
        guard liveSession == thisSession else { return }
        if let text, !text.isEmpty {
            liveHeardSomething = true
            onHeard(text)
        }
        if let errorCode, errorCode != 1110, onDevice, !liveHeardSomething {
            print("[Echo speech] On-device live captions failed (\(errorCode)); using Apple's server recogniser.")
            liveOnDeviceFailed = true
            startListening(expecting: expecting, onHeard: onHeard)
        }
    }

    private nonisolated static func liveHandler(
        _ deliver: @escaping @Sendable (String?, Int?) -> Void
    ) -> (SFSpeechRecognitionResult?, (any Error)?) -> Void {
        { result, error in
            let code = (error as NSError?)?.code
            if let error = error as NSError? {
                print("[Echo speech] Live captions ended: \(error.domain) \(error.code) \(error.localizedDescription)")
            }
            deliver(result?.bestTranscription.formattedString, code)
        }
    }

    func stopListening() {
        liveSession += 1
        liveHeardSomething = false
        if liveEngine.isRunning {
            liveEngine.stop()
            liveEngine.inputNode.removeTap(onBus: 0)
        }
        liveRequest?.endAudio()
        liveTask?.cancel()
        liveRequest = nil
        liveTask = nil
    }
}

// Returns scripted text for previews and tests.
@MainActor
final class DummySpeechRecognitionService: SpeechRecognitionService {
    var heardText: String?
    var isAvailable = true

    func requestPermission() async -> Bool { true }

    func prepare() async -> Bool { isAvailable }

    func transcribe(_ recording: RecordingResult, expecting: [String]) async -> String {
        try? await Task.sleep(for: .milliseconds(600))
        return heardText ?? expecting.first ?? ""
    }

    private var listenTask: Task<Void, Never>?

    func startListening(expecting: [String], onHeard: @escaping @MainActor (String) -> Void) {
        listenTask?.cancel()
        let text = heardText ?? expecting.first ?? ""
        listenTask = Task {
            try? await Task.sleep(for: .milliseconds(800))
            guard !Task.isCancelled else { return }
            onHeard(text)
        }
    }

    func stopListening() {
        listenTask?.cancel()
        listenTask = nil
    }
}
