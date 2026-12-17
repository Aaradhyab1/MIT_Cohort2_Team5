// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Runs Words: plays each word, records the child, checks the speech, and offers sound-by-sound help.
@Observable
@MainActor
final class WordsPracticeViewModel {

    static let voiceThreshold = 0.01

    static let maxRecordingSeconds = 5

    static let wordsPerSession = 5

    private(set) var phase: WordsPracticePhase = .preparing
    private(set) var itemIndex = 0
    private(set) var heardText = ""
    private(set) var highlightedSoundIndex: Int?
    private(set) var isPlayingRecording = false

    private let exerciseId: String
    private let items: [WordPracticeItem]
    private let recording: any RecordingService
    private let speech: any SpeechRecognitionService
    private let voice: any SpeechSynthesisService
    private let progress: any ProgressRepository
    private let router: AppRouter

    private var lastRecording: RecordingResult?
    private var correctItemIds: Set<String> = []
    private var task: Task<Void, Never>?

    private var lastLiveText = ""
    private var silenceTask: Task<Void, Never>?

    private var endOfSpeechTask: Task<Void, Never>?

    static let stopAfterSpeech: Duration = .milliseconds(700)
    static let stopAfterCorrectWord: Duration = .milliseconds(250)
    static let speechLevel = 0.1
    static let quietLevel = 0.04
    static let quietToStop: Duration = .milliseconds(800)

    // Words come from the exercise's items in the content repository; a few are picked each session, shortest first.
    init(
        exerciseId: String,
        content: any ContentRepository,
        recording: any RecordingService,
        speech: any SpeechRecognitionService,
        voice: any SpeechSynthesisService,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        
        self.exerciseId = exerciseId
        let allWords = (content.exercise(id: exerciseId)?.items ?? []).map(WordPracticeItem.init)

        self.items = Array(allWords.shuffled().prefix(Self.wordsPerSession))
            .sorted { $0.word.count < $1.word.count }
        
        self.recording = recording
        self.speech = speech
        self.voice = voice
        self.progress = progress
        self.router = router
    }

    private var currentItem: WordPracticeItem? {
        items.indices.contains(itemIndex) ? items[itemIndex] : nil
    }

    var word: String { currentItem?.word ?? "" }

    var positionText: String { "Word \(itemIndex + 1)" }

    var soundChips: [String] { currentItem?.soundChips ?? [] }

    var hint: String { currentItem?.hint ?? "" }

    var isLastItem: Bool { itemIndex >= items.count - 1 }

    var wordCount: Int { items.count }

    private var acceptedAnswers: [String] { currentItem?.acceptedAnswers ?? [] }

    private var parts: [WordPart] { currentItem?.parts ?? [] }

    // Instruction line under the word for each step.
    var instruction: String {
        switch phase {
        case .preparing: "Getting ready…"
        case .listen: "Tap play to hear the word."
        case .playing: "Listening…"
        case .listened: "Press Record when you are ready."
        case .readyToRecord: "Tap the mic, then say the word."
        case .recording: "Speak now. Tap stop when you're done."
        case .checking: "Checking…"
        case .result(.correct): "Great job! You said it beautifully."
        case .result: "Almost there! Let's practise together."
        case .help, .guidedHelp: "Follow each sound, then say the word."
        case .noVoice: "I didn't hear that. Let's try again."
        case .notUnderstood: "I couldn't catch the word. Listen to your recording, then try again."
        case .recordingFailed: "The microphone didn't start. Please try again."
        case .micDenied: "Allow microphone access to practise."
        case .unavailable: "Speech checking isn't available on this iPhone yet."
        case .finished: ""
        }
    }

    var heardDescription: String? {
        heardText.isEmpty ? nil : "We heard: “\(heardText)”"
    }

    var recordingDuration: String {
        let seconds = Int((lastRecording?.duration ?? 0).rounded())
        return String(format: "0:%02d", seconds)
    }

    // Prepares on-device speech recognition before the first word.
    func onAppear() async {
        
        guard phase == .preparing else { return }
        phase = await speech.prepare() ? .listen : .unavailable
    
    }

    // Plays the word with the shared voice.
    func didTapPlay() {
        phase = .playing
        task?.cancel()
        task = Task {
            await voice.speak(word, slowly: false)
            if phase == .playing { phase = .listened }
        }
    }

    func didTapPause() {
        task?.cancel()
        voice.stop()
        phase = .listened
    }

    func didTapRecord() {
        didTapMicrophone()
    }

    // Asks permission, records, and listens live; recording stops by itself when the child goes quiet.
    func didTapMicrophone() {
        task?.cancel()
        voice.stop()
        task = Task {
            let micAllowed = await recording.requestPermission()
            let speechAllowed = await speech.requestPermission()
            guard micAllowed, speechAllowed else {
                phase = .micDenied
                return
            }
            heardText = ""
            recording.startRecording()
            guard recording.isRecording else {
                phase = .recordingFailed
                return
            }
            phase = .recording
            lastLiveText = ""
            
            speech.startListening(expecting: acceptedAnswers) { [weak self] text in
                self?.heardWhileRecording(text)
            
            }
            watchForEndOfSpeech()

            try? await Task.sleep(for: .seconds(Self.maxRecordingSeconds))
            if !Task.isCancelled { await finishRecording() }
        }
    }

    private func heardWhileRecording(_ text: String) {
        guard phase == .recording, !PronunciationScorer.normalized(text).isEmpty else { return }
        
        lastLiveText = text
        let wait = PronunciationScorer.judge(heard: text, accepted: acceptedAnswers) == .correct
            ? Self.stopAfterCorrectWord : Self.stopAfterSpeech
        silenceTask?.cancel()
        silenceTask = Task {
            try? await Task.sleep(for: wait)
            guard !Task.isCancelled, phase == .recording else { return }
            didTapStop()
        }
    }

    private func watchForEndOfSpeech() {
        endOfSpeechTask?.cancel()
        endOfSpeechTask = Task { [weak self] in
            var heardVoice = false
            var quietSince: ContinuousClock.Instant?
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard let self, self.phase == .recording, !Task.isCancelled else { return }
                let level = self.recording.currentLevel
                if level >= Self.speechLevel {
                    heardVoice = true
                    quietSince = nil
                } else if heardVoice, level < Self.quietLevel {
                    let start = quietSince ?? .now
                    quietSince = start
                    if ContinuousClock.now - start >= Self.quietToStop {
                        self.didTapStop()
                        return
                    }
                } else {
                    quietSince = nil
                }
            }
        }
    }

    func didTapStop() {
        endOfSpeechTask?.cancel()
        endOfSpeechTask = nil
        silenceTask?.cancel()
        silenceTask = nil
        task?.cancel()
        task = Task { await finishRecording() }
    }

    // Checks the recording: no voice, live text already correct, or transcribe and judge correct, close or incorrect.
    private func finishRecording() async {
        speech.stopListening()
        endOfSpeechTask?.cancel()
        endOfSpeechTask = nil
        silenceTask?.cancel()
        silenceTask = nil
        guard phase == .recording else { return }
        let result = recording.stopRecording()
        lastRecording = result

        guard result.peakLevel >= Self.voiceThreshold else {
            phase = .noVoice
            return
        }

        if PronunciationScorer.judge(heard: lastLiveText, accepted: acceptedAnswers) == .correct {
            heardText = lastLiveText
            markCurrentWordCorrect()
            phase = .result(.correct)
            return
        }

        phase = .checking
        heardText = await speech.transcribe(result, expecting: acceptedAnswers)
        if PronunciationScorer.normalized(heardText).isEmpty { heardText = lastLiveText }
        guard !PronunciationScorer.normalized(heardText).isEmpty else {
            phase = .notUnderstood
            return
        }

        var verdict = PronunciationScorer.judge(heard: heardText, accepted: acceptedAnswers)
        if verdict != .correct, !lastLiveText.isEmpty {
            let liveVerdict = PronunciationScorer.judge(heard: lastLiveText, accepted: acceptedAnswers)
            if liveVerdict == .correct || (liveVerdict == .close && verdict == .incorrect) {
                verdict = liveVerdict
                heardText = lastLiveText
            }
        }
        if verdict == .correct { markCurrentWordCorrect() }
        phase = .result(verdict)
    }

    func didTapPlayRecording() {
        guard let lastRecording, !isPlayingRecording else { return }
        isPlayingRecording = true
        Task {
            await recording.playRecording(lastRecording)
            isPlayingRecording = false
        }
    }

    func didTapHearPronunciation() {
        playGuidedHelp()
    }

    // Help: says each sound part in turn while its chip lights up, then the whole word slowly.
    func playGuidedHelp() {
        task?.cancel()
        voice.stop()
        phase = .guidedHelp
        let wordParts = self.parts
        task = Task {
            for (index, part) in wordParts.enumerated() {
                guard !Task.isCancelled else { return }
                highlightedSoundIndex = index
                await say(part)
                try? await Task.sleep(for: .milliseconds(250))
            }
            highlightedSoundIndex = nil
            guard !Task.isCancelled else { return }
            if wordParts.count > 1 { await voice.speak(word, slowly: true) }
            if phase == .guidedHelp { phase = .help }
        }
    }

    func didTapSound(at index: Int) {
        guard parts.indices.contains(index) else { return }
        task?.cancel()
        voice.stop()
        highlightedSoundIndex = index
        let part = parts[index]
        task = Task {
            await say(part)
            highlightedSoundIndex = nil
        }
    }

    private func say(_ part: WordPart) async {
        await voice.speak(part.sound ?? part.chip.lowercased(), slowly: true)
    }

    // Back to recording the same word.
    func didTapTryAgain() {
        task?.cancel()
        voice.stop()
        highlightedSoundIndex = nil
        heardText = ""
        phase = .readyToRecord
    }

    // Next word, or finish after the last one.
    func didTapNext() {
        task?.cancel()
        voice.stop()
        if isLastItem {
            finish()
        } else {
            itemIndex += 1
            heardText = ""
            lastRecording = nil
            phase = .listen
        }
    }

    // Back leaves directly before practice starts, otherwise shows the leave overlay.
    func didTapBack() {
        switch phase {
        case .finished, .preparing, .unavailable:
            didTapGoBack()
        default:
            router.presentLeavePractice()
        }
    }

    func didTapGoBack() {
        stopAll()
        router.back()
    }

    func stopAll() {
        task?.cancel()
        endOfSpeechTask?.cancel()
        endOfSpeechTask = nil
        silenceTask?.cancel()
        silenceTask = nil
        speech.stopListening()
        voice.stop()
        if recording.isRecording { _ = recording.stopRecording() }
    }

    private func markCurrentWordCorrect() {
        if let id = currentItem?.id { correctItemIds.insert(id) }
    }

    // Saves correct words out of all words and opens the shared completion screen.
    private func finish() {
        let outcome = progress.finish(exerciseId: exerciseId, correct: correctItemIds.count, total: items.count)
        phase = .finished(outcome)
        router.go(.completion(exerciseId: exerciseId, outcome: outcome))
    }
}
