import Foundation
import Observation

/* Words: hear the word, say it once, and the app checks it with speech recognition.
Flow per word: listen → record → checking → result. From the result the child canget pronunciation help (each sound, then the word, said slowly) and try again.
The screen's states are listed in `WordsPracticePhase`.
 */

@Observable /// Marks this class so SwiftUI can observe its properties and refresh the screen when relevant values change.
@MainActor
final class WordsPracticeViewModel {

    static let voiceThreshold = 0.01     /// Below this loudness (0 ... 1) the recording counts as silence.

    static let maxRecordingSeconds = 5     /// Recording stops on its own after this long.

    static let wordsPerSession = 5     /* How many words one practice uses. They are picked at random from the exercise's word list, so each practice shows a different mix. */

    private(set) var phase: WordsPracticePhase = .preparing /// Stores the current phase, starting with .preparing. Other code can read it, but only this class can change it.
    private(set) var itemIndex = 0 /// Stores the position of the current word. It starts at 0
    private(set) var heardText = "" /// Stores the words speech recognition understood.
    private(set) var highlightedSoundIndex: Int? /// Stores which sound chip is highlighted during pronunciation help.
    private(set) var isPlayingRecording = false /// Tracks whether the child’s recording is currently playing.

    private let exerciseId: String /// Stores the ID of the exercise being practised.
    private let items: [WordPracticeItem] /// Stores the selected words for this session.Stores the selected words for this session.
    private let recording: any RecordingService
    private let speech: any SpeechRecognitionService
    private let voice: any SpeechSynthesisService
    private let progress: any ProgressRepository
    private let router: AppRouter /* These are tools the view model relies on:
                                   - recording records and plays audio.
                                   - speech prepares speech recognition and transcribes recordings.
                                   - voice speaks words aloud.
                                   - progress saves the result.
                                   - router navigates between screens.
                                   any means the property can hold an instance of a type that conforms to that service protocol. */

    private var lastRecording: RecordingResult? /// Stores the most recent recording, if one exists.
    private var correctItemIds: Set<String> = [] /// Keeps the IDs of words answered correctly.
    private var task: Task<Void, Never>? /* Stores the current asynchronous task, such as speaking a word. The view model can cancel it when needed. Void means it returns no value; Never means it doesn’t throw an error. */

    private var lastLiveText = "" /// Stores the latest words recognized while the child is speaking.
    private var silenceTask: Task<Void, Never>? /// Stores a timer task that stops recording after the child has stopped speaking.

    private var endOfSpeechTask: Task<Void, Never>? /// Watches the microphone level and stops the recording once the child goes quiet.

    static let stopAfterSpeech: Duration = .milliseconds(700) /// How long the app waits after the last new words before it ends the recording.
    static let stopAfterCorrectWord: Duration = .milliseconds(250) /// The word was heard right: stop almost at once (a short tail so the end of the word is recorded).
    static let speechLevel = 0.1 /// Louder than this (about −20 dB) counts as the child talking.
    static let quietLevel = 0.04 /// Quieter than this (about −28 dB) counts as silence after talking.
    static let quietToStop: Duration = .milliseconds(800) /// Silence this long after talking ends the recording, even if live captions are slow.

    init(
        exerciseId: String,
        content: any ContentRepository,
        recording: any RecordingService,
        speech: any SpeechRecognitionService,
        voice: any SpeechSynthesisService,
        progress: any ProgressRepository,
        router: AppRouter
    ) { /// Defines how to create this view model. It receives the exercise ID and the services it needs.
        
        self.exerciseId = exerciseId
        let allWords = (content.exercise(id: exerciseId)?.items ?? []).map(WordPracticeItem.init) /* Gets the exercise’s items from the content repository and converts each one into a WordPracticeItem.
                                                                                                   - content.exercise(id: exerciseId) looks up the exercise.
                                                                                                   - ?.items gets its items if the exercise exists.
                                                                                                   - ?? [] uses an empty list if it doesn’t.
                                                                                                   - .map(WordPracticeItem.init) converts each item. */

        self.items = Array(allWords.shuffled().prefix(Self.wordsPerSession))
            .sorted { $0.word.count < $1.word.count } /// Shuffles the words, takes up to five, then sorts those selected words from shortest to longest. Self.wordsPerSession refers to the constant on this type.
        
        self.recording = recording
        self.speech = speech
        self.voice = voice
        self.progress = progress
        self.router = router
    }

    // Current word

    private var currentItem: WordPracticeItem? {
        items.indices.contains(itemIndex) ? items[itemIndex] : nil
    } /// Returns the word at itemIndex if that index exists. Otherwise, it returns nil. This avoids trying to read outside the array.

    var word: String { currentItem?.word ?? "" } /// Provides the current word, or an empty string if there is no current item.

    var positionText: String { "Word \(itemIndex + 1)" } /// Builds the position label shown on the screen. The index starts at zero, so it adds one for display.

    var soundChips: [String] { currentItem?.soundChips ?? [] } /// Provides the current word’s chip labels, or an empty list if there is no current item.

    var hint: String { currentItem?.hint ?? "" } /// Provides the current word’s pronunciation hint, or an empty string.

    var isLastItem: Bool { itemIndex >= items.count - 1 } /// Checks whether the current word is the last one in the session.

    var wordCount: Int { items.count } /// Returns the number of selected words in the session.

    private var acceptedAnswers: [String] { currentItem?.acceptedAnswers ?? [] } /// Provides the answers that should count as correct for this word, or an empty list if there’s no current item.

    private var parts: [WordPart] { currentItem?.parts ?? [] } /// Provides the pronunciation parts for this word, or an empty list.

    // Screen text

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
    } /// If heardText is empty, this returns nil and there’s nothing to display. Otherwise, it creates a sentence showing the recognized words. ? on String? means the returned value may be missing.

    var recordingDuration: String {
        let seconds = Int((lastRecording?.duration ?? 0).rounded())
        return String(format: "0:%02d", seconds)
    }

    // Lifecycle

    func onAppear() async {
        
        guard phase == .preparing else { return }
        phase = await speech.prepare() ? .listen : .unavailable /// Waits for speech recognition to prepare. If it succeeds, the phase becomes .listen; if it fails, the phase becomes .unavailable.
    
    } ///Defines an asynchronous method called when the screen appears.

    // Listening

    func didTapPlay() {
        phase = .playing /// When the child taps Play, change the phase to .playing.
        task?.cancel() /// Cancel any earlier task, if one exists.
        task = Task {
            await voice.speak(word, slowly: false) /// Start a new asynchronous task that speaks the current word at normal speed.
            if phase == .playing { phase = .listened }
        }
    }

    func didTapPause() {
        task?.cancel()
        voice.stop()
        phase = .listened
    }

    /// "Record" after listening: starts recording straight away, with no extra mic screen.
    func didTapRecord() {
        didTapMicrophone()
    }

    // Recording

    func didTapMicrophone() { /// When the microphone is tapped, cancel the current task and stop any spoken audio.
        task?.cancel()
        voice.stop()
        task = Task {
            let micAllowed = await recording.requestPermission()
            let speechAllowed = await speech.requestPermission() /// Ask for microphone permission and speech-recognition permission.
            guard micAllowed, speechAllowed else {
                phase = .micDenied
                return
            } /// If either permission is missing, show the microphone-permission phase and stop this task.
            heardText = ""
            recording.startRecording()
            guard recording.isRecording else {
                phase = .recordingFailed
                return
            } /// Check whether recording actually started. If it didn’t, set the failure phase and stop here.
            phase = .recording
            lastLiveText = ""
            
            speech.startListening(expecting: acceptedAnswers) { [weak self] text in
                self?.heardWhileRecording(text) /// [weak self] avoids the callback strongly retaining the view model, which could keep it in memory longer than needed. self? means call the method only if the view model still exists.
            
            } /// Start live speech recognition, telling it which answers are expected. Each time it returns recognized text, call heardWhileRecording.
            watchForEndOfSpeech()

            try? await Task.sleep(for: .seconds(Self.maxRecordingSeconds))
            if !Task.isCancelled { await finishRecording() }
        }
    }

    /// Live captions: each time new words arrive, restart a 1-second timer. When the child has stopped talking for 1 second, recording stops by itself.
    
    private func heardWhileRecording(_ text: String) { /// Handles text received from live speech recognition.
        guard phase == .recording, !PronunciationScorer.normalized(text).isEmpty else { return } /// Continue only if the app is recording and the recognized text contains something meaningful after normalization. Otherwise, return without doing anything.
        
        lastLiveText = text
        // The word is already right: no need to wait for more.
        let wait = PronunciationScorer.judge(heard: text, accepted: acceptedAnswers) == .correct
            ? Self.stopAfterCorrectWord : Self.stopAfterSpeech
        silenceTask?.cancel()
        silenceTask = Task {
            try? await Task.sleep(for: wait)
            guard !Task.isCancelled, phase == .recording else { return }
            didTapStop()
        }
    }

    /// Backup for slow or missing live captions: the microphone level. Once the child has
    /// talked and then been quiet for `quietToStop`, the recording ends.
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
    } /// When Stop is tapped—or the silence timer calls this method—it cancels the silence timer and recording timeout task, then starts the recording-finish process.

    private func finishRecording() async { /// Stops live speech recognition.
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
        } /// Check whether the recording was loud enough to count as speech. If it was too quiet, show the “no voice” phase and stop here.

        // Live captions already heard the word right: show the result straight away,
        // without a second, slower pass over the recording.
        if PronunciationScorer.judge(heard: lastLiveText, accepted: acceptedAnswers) == .correct {
            heardText = lastLiveText
            markCurrentWordCorrect()
            phase = .result(.correct)
            return
        }

        phase = .checking
        heardText = await speech.transcribe(result, expecting: acceptedAnswers) /// Ask speech recognition to transcribe the recording, using the accepted answers as context.
        if PronunciationScorer.normalized(heardText).isEmpty { heardText = lastLiveText } /// If the final transcription is empty, use the words recognized live while recording.
        guard !PronunciationScorer.normalized(heardText).isEmpty else {
            phase = .notUnderstood
            return
        } /// If there is still no recognized text, show the “not understood” phase and stop here.

        var verdict = PronunciationScorer.judge(heard: heardText, accepted: acceptedAnswers) /// Compare the recognized text with the accepted answers. The result is a verdict such as correct, close, or incorrect.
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

    func didTapPlayRecording() { /// Defines what happens when the child taps the recording replay button.
        guard let lastRecording, !isPlayingRecording else { return }
        isPlayingRecording = true
        Task {
            await recording.playRecording(lastRecording)
            isPlayingRecording = false
        }
    }

    // Pronunciation help

    func didTapHearPronunciation() {
        playGuidedHelp()
    }

    /// Says the word syllable by syllable ("ap" … "pull") while highlighting each chip,
    /// then the whole word, slowly. A one-syllable word ("dog") is said once, whole.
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
                try? await Task.sleep(for: .milliseconds(250))   // short gap between parts
            }
            highlightedSoundIndex = nil
            guard !Task.isCancelled else { return }
            // A one-syllable word was already said whole; longer words are joined back up.
            if wordParts.count > 1 { await voice.speak(word, slowly: true) }
            if phase == .guidedHelp { phase = .help }
        }
    }

    /// Tapping a chip says just that part.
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

    /// Says one part as a normal, smooth syllable. The content spells each part the way
    /// it sounds ("wah", "ter"), so the voice reads it like a word instead of stitching
    /// phonetic symbols together (which made it break up).
    private func say(_ part: WordPart) async {
        await voice.speak(part.sound ?? part.chip.lowercased(), slowly: true)
    }

    func didTapTryAgain() {
        task?.cancel()
        voice.stop()
        highlightedSoundIndex = nil
        heardText = ""
        phase = .readyToRecord
    }

    // Moving on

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

    /// Back button. During practice it opens the shared "Leave this practice?" overlay;
    /// where nothing is in progress it simply goes back.
    func didTapBack() {
        switch phase {
        case .finished, .preparing, .unavailable:
            didTapGoBack()
        default:
            router.presentLeavePractice()
        }
    }

    /// "Go back" when speech checking is unavailable.
    func didTapGoBack() {
        stopAll()
        router.back()
    }

    /// Stops the voice and any recording. The screen calls it when it disappears,
    /// including after "Leave" on the shared overlay.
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

    // Private

    private func markCurrentWordCorrect() {
        if let id = currentItem?.id { correctItemIds.insert(id) }
    }

    /// Saves the score and opens the shared completion screen.
    private func finish() {
        let outcome = progress.finish(exerciseId: exerciseId, correct: correctItemIds.count, total: items.count)
        phase = .finished(outcome)
        router.go(.completion(exerciseId: exerciseId, outcome: outcome))
    }
}
