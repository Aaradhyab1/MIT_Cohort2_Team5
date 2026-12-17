// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Runs Sentences: listens live while the child reads, highlights words, scores each passage and saves progress.
@Observable
@MainActor
final class SentencesPracticeViewModel {
    static let wordsLeftForSilenceToEnd = 2

    // How long to wait after the last words before ending the reading, so a final word is not cut off.
    enum IdleEnd {
        static let lastWordTried: Duration = .milliseconds(700)
        static let lastWordHalfHeard: Duration = .milliseconds(1000)
        static let lastWordMissing: Duration = .seconds(2)
        static let twoWordsLeft: Duration = .seconds(3)
        static let finalWordsTimeout: Duration = .seconds(2)
    }

    private(set) var phase: SentencesPracticePhase = .idle
    private(set) var passageIndex = 0
    private(set) var readCount = 0
    private(set) var correctWords: Set<Int> = []
    private(set) var incorrectWords: Set<Int> = []

    var selectedWord: ReadingWord?
    private(set) var isSayingWord = false

    let title: String
    private let exerciseId: String
    private let passages: [ReadingPassage]
    private let reader: any ReadAloudService
    private let voice: any SpeechSynthesisService
    private let progress: any ProgressRepository
    private let router: AppRouter

    private var tracker: ReadingTracker
    private var heardSessions: [[HeardWord]] = []
    private var passageResults: [Int: SentencesResult] = [:]
    private var task: Task<Void, Never>?
    private var isFinishing = false
    private var endTimer: Task<Void, Never>?

    // Picks which passages this practice plays from the exercise's pool.
    static func passagesForThisPractice(pool: [ReadingPassage], count: Int, random: Bool) -> [ReadingPassage] {
        let count = count > 0 ? min(count, pool.count) : pool.count
        guard random else { return Array(pool.prefix(count)) }
        let picked = Set(pool.indices.shuffled().prefix(count))
        return pool.indices.filter(picked.contains).map { pool[$0] }
    }

    // Passages come from the exercise's items in the content repository.
    init(
        exerciseId: String,
        content: any ContentRepository,
        reader: any ReadAloudService,
        voice: any SpeechSynthesisService,
        progress: any ProgressRepository,
        router: AppRouter,
        picksRandomPassages: Bool = false
    ) {
        let exercise = content.exercise(id: exerciseId)
        self.exerciseId = exerciseId
        self.title = exercise?.title ?? "Sentences"
        let passages = Self.passagesForThisPractice(
            pool: (exercise?.items ?? []).map(ReadingPassage.init),
            count: exercise?.repetitions ?? 0,
            random: picksRandomPassages
        )
        self.passages = passages
        self.tracker = ReadingTracker(words: passages.first?.words.map(\.spoken) ?? [])
        self.reader = reader
        self.voice = voice
        self.progress = progress
        self.router = router
    }

    var words: [ReadingWord] { currentPassage?.words ?? [] }

    var positionText: String? {
        passages.count > 1 ? "Sentence \(passageIndex + 1) of \(passages.count)" : nil
    }

    // Colour for each word chip from the tracker's progress.
    func highlight(for word: ReadingWord) -> WordHighlight {
        if correctWords.contains(word.id) { return .read }
        if incorrectWords.contains(word.id) { return .incorrect }
        if phase == .reading && word.id == readCount { return .current }
        return .none
    }

    var status: String? {
        switch phase {
        case .idle: nil
        case .reading: "Reading aloud…"
        case .paused: "Tap to continue reading"
        case .noSpeech: "I didn't hear any words. Tap the mic and read aloud."
        case .interrupted: "Reading stopped for a call or another app. Tap to keep reading."
        case .recognitionFailed: "I couldn't follow that. Tap the mic to keep reading."
        case .micFailed(.noMicrophone): "No microphone found. Connect one, or try on an iPhone."
        case .micFailed(.recognizerUnavailable): "Speech recognition isn't available right now. Tap to try again."
        case .micFailed(.audioFailed): "The microphone didn't start. Tap to try again."
        case .micDenied: "Allow the microphone and speech access to read aloud."
        case .completed: nil
        }
    }

    var showsMicrophone: Bool {
        switch phase {
        case .micDenied, .completed: false
        default: true
        }
    }

    var isReading: Bool { phase == .reading }

    var isLastPassage: Bool { passageIndex >= passages.count - 1 }

    var result: SentencesResult? {
        if case .completed(let result) = phase { return result }
        return nil
    }

    // Mic button toggles reading and pausing.
    func didTapMicrophone() {
        if phase == .reading {
            pause()
        } else {
            startReading()
        }
    }

    func startReading() {
        guard currentPassage != nil, !tracker.isFinished, result == nil else { return }
        task?.cancel()
        voice.stop()
        task = Task {
            guard await reader.requestPermission() else {
                phase = .micDenied
                return
            }
            guard !Task.isCancelled else { return }
            listen()
        }
    }

    // Starts the live read-aloud listener; heard words, quiet moments and stops come back through callbacks.
    private func listen() {
        guard let passage = currentPassage else { return }
        isFinishing = false
        endTimer?.cancel()
        heardSessions.append([])
        let failure = reader.start(
            expecting: passage.text(from: tracker.position),
            onHeard: { [weak self] heard in self?.didHear(heard) },
            onQuiet: { [weak self] quiet in self?.didGoQuiet(quiet) },
            onStopped: { [weak self] reason in self?.didStopListening(reason) }
        )
        if let failure {
            heardSessions.removeLast()
            phase = .micFailed(failure)
        } else {
            phase = .reading
        }
    }

    func pause() {
        guard phase == .reading else { return }
        reader.stop()
        isFinishing = false
        endTimer?.cancel()
        phase = .paused
    }

    // Each live update re-aligns the heard words with the passage and may schedule the end.
    private func didHear(_ heard: [HeardWord]) {
        guard phase == .reading else { return }
        if !heardSessions.isEmpty { heardSessions[heardSessions.count - 1] = heard }
        updateTracker(settled: false)
        if tracker.isFinished && tracker.isLastWordCorrect {
            finishPassage()
        } else if !isFinishing {
            scheduleIdleEnd()
        }
    }

    private func scheduleIdleEnd() {
        endTimer?.cancel()
        let wait: Duration
        if tracker.isFinished {
            wait = IdleEnd.lastWordTried
        } else if tracker.remainingCount == 1 {
            wait = tracker.isHearingCurrentWord ? IdleEnd.lastWordHalfHeard : IdleEnd.lastWordMissing
        } else if tracker.remainingCount <= Self.wordsLeftForSilenceToEnd {
            wait = IdleEnd.twoWordsLeft
        } else {
            return
        }
        endTimer = Task { [weak self] in
            try? await Task.sleep(for: wait)
            guard !Task.isCancelled, let self, self.phase == .reading, !self.isFinishing else { return }
            self.endReading()
        }
    }

    // A pause or long silence near the end of the passage ends the reading.
    private func didGoQuiet(_ quiet: ReadAloudQuiet) {
        guard phase == .reading, !isFinishing, hasHeardWords else { return }
        switch quiet {
        case .pause:
            if tracker.isFinished || (tracker.isHearingCurrentWord && tracker.remainingCount == 1) {
                endReading()
            }
        case .long:
            if tracker.remainingCount <= Self.wordsLeftForSilenceToEnd { endReading() }
        }
    }

    private func endReading() {
        isFinishing = true
        endTimer?.cancel()
        reader.finish()
        endTimer = Task { [weak self] in
            try? await Task.sleep(for: IdleEnd.finalWordsTimeout)
            guard !Task.isCancelled, let self, self.phase == .reading, self.isFinishing else { return }
            self.finishPassage()
        }
    }

    // Handles the listener stopping: finish, carry on, pause, or show a recovery state.
    private func didStopListening(_ reason: ReadAloudStop) {
        guard phase == .reading else { return }
        if isFinishing, reason != .interrupted, hasHeardWords {
            finishPassage()
            return
        }
        isFinishing = false
        let heardInSession = heardSessions.last?.isEmpty == false
        switch reason {
        case .interrupted:
            phase = .interrupted
        case .recognizerEnded where heardInSession && tracker.remainingCount <= ReadingTracker.lookAhead:
            finishPassage()
        case .recognizerEnded where heardInSession, .failed where heardInSession:
            listen()
            if phase != .reading { phase = .recognitionFailed }
        case .recognizerEnded:
            phase = hasHeardWords ? .paused : .noSpeech
        case .failed:
            phase = .recognitionFailed
        }
    }

    private var heardWords: [HeardWord] {
        heardSessions.flatMap { $0 }
    }

    private var hasHeardWords: Bool { !heardWords.isEmpty }

    private func updateTracker(settled: Bool) {
        tracker.align(heard: heardWords, settled: settled)
        readCount = tracker.position
        correctWords = tracker.matched
        incorrectWords = tracker.incorrect
    }

    // Final alignment, accuracy for this passage, and progress saved after the last passage.
    private func finishPassage() {
        endTimer?.cancel()
        reader.stop()
        isFinishing = false
        guard hasHeardWords else {
            phase = .noSpeech
            return
        }
        updateTracker(settled: true)
        let result = SentencesResult(correctWords: tracker.correctCount, totalWords: tracker.expectedCount)
        passageResults[passageIndex] = result
        if isLastPassage { saveProgress() }
        phase = .completed(result)
    }

    // Tapping a word pauses reading and opens its pronunciation sheet.
    func didTapWord(_ word: ReadingWord) {
        pause()
        selectedWord = word
    }

    func didTapHearPronunciation() {
        guard let word = selectedWord, !isSayingWord else { return }
        isSayingWord = true
        Task {
            await voice.speak(word.spoken, slowly: true)
            isSayingWord = false
        }
    }

    func didCloseSheet() {
        voice.stop()
        isSayingWord = false
        selectedWord = nil
    }

    var continueTitle: String { isLastPassage ? "Back to home" : "Next sentence" }

    // Next sentence, or back to the Speaking home after the last one.
    func didTapContinue() {
        guard result != nil else { return }
        if isLastPassage {
            stopAll()
            router.popToRoot()
        } else {
            showPassage(passageIndex + 1)
        }
    }

    // Reads the same passage again from the start; its old result is dropped.
    func didTapTryAgain() {
        stopAll()
        passageResults[passageIndex] = nil
        showPassage(passageIndex)
    }

    // Back pauses reading and shows the leave overlay.
    func didTapBack() {
        pause()
        router.presentLeavePractice()
    }

    func stopAll() {
        task?.cancel()
        endTimer?.cancel()
        reader.stop()
        voice.stop()
        isFinishing = false
        if phase == .reading { phase = .paused }
    }

    private var currentPassage: ReadingPassage? {
        passages.indices.contains(passageIndex) ? passages[passageIndex] : nil
    }

    private func showPassage(_ index: Int) {
        passageIndex = index
        tracker = ReadingTracker(words: words.map(\.spoken))
        heardSessions = []
        isFinishing = false
        endTimer?.cancel()
        readCount = tracker.position
        correctWords = []
        incorrectWords = []
        selectedWord = nil
        phase = .idle
    }

    // Saves correct and total words across all passages to the progress repository.
    private func saveProgress() {
        let results = passageResults.values
        let correct = results.map(\.correctWords).reduce(0, +)
        let total = results.map(\.totalWords).reduce(0, +)
        _ = progress.finish(exerciseId: exerciseId, correct: correct, total: max(total, 1))
    }
}
