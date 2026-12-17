// Foundation: for TimeInterval and Data.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Runs one story: narrates each page, then the Ordering and Matching questions, then saves the score.
@Observable
@MainActor
final class StoryPlayerViewModel {

    enum State: Equatable {
        case loading
        case listening(pageIndex: Int)
        case ordering
        case matching
        case complete(allCorrectFirstTime: Bool)
        case error(String)
    }

    enum Playback: Equatable {
        case ready
        case playing
        case paused
        case finished
    }

    struct Page: Identifiable, Hashable {
        let id: String
        let text: String
        let image: String
        let audio: String
    }

    let exerciseId: String
    private(set) var state: State = .loading
    private(set) var playback: Playback = .ready
    private(set) var pages: [Page] = []
    private(set) var ordering: OrderingViewModel?
    private(set) var matching: MatchingViewModel?

    private(set) var playbackFraction: Double = 0
    private(set) var speed: NarrationSpeed = .normal
    private(set) var hasHeardPage = false
    private(set) var errorMessage: String?
    private var isDraggingSlider = false
    private var measuredDuration: TimeInterval?
    private var measuring: Task<Void, Never>?

    private let content: any ContentRepository
    private let narrator: any StoryNarrationService
    private let progress: any ProgressRepository
    private let router: AppRouter
    private var correctFirstTime = 0
    private var solvedCount = 0

    // Narrator events (started, progress, finished, failed) come back through onEvent into handle(_:).
    init(
        exerciseId: String,
        content: any ContentRepository,
        narrator: any StoryNarrationService,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        self.exerciseId = exerciseId
        self.content = content
        self.narrator = narrator
        self.progress = progress
        self.router = router
        narrator.onEvent = { [weak self] event in
            self?.handle(event)
        }
        load()
    }

    // Screen state for the View: current page, audio bar times, the Next button and the question label.
    var currentPage: Page? {
        guard case .listening(let index) = state, pages.indices.contains(index) else { return nil }
        return pages[index]
    }

    var isOnStoryPage: Bool {
        currentPage != nil
    }

    var durationText: String {
        Self.timeText(storyDuration)
    }

    var elapsedText: String {
        Self.timeText(storyDuration * playbackFraction)
    }

    var canGoNext: Bool {
        hasHeardPage
    }

    var questionLabel: String? {
        let total = questionCount
        switch state {
        case .ordering:
            return "Question 1 of \(total)"
        case .matching:
            return "Question \(ordering == nil ? 1 : 2) of \(total)"
        default:
            return nil
        }
    }

    // Audio bar button: starts, pauses, resumes or replays the narration with the shared app voice.
    func didTapPlay() {
        guard let page = currentPage else { return }
        errorMessage = nil
        switch playback {
        case .ready:
            narrator.speak(page.text, from: playbackFraction, speed: speed)
        case .playing:
            narrator.pause()
        case .paused:
            narrator.resume()
        case .finished:
            playbackFraction = 0
            narrator.speak(page.text, from: 0, speed: speed)
        }
    }

    // Changes narration speed and re-measures the length; the speed menu is hidden, so this stays at normal.
    func didSelectSpeed(_ newSpeed: NarrationSpeed) {
        guard newSpeed != speed else { return }
        speed = newSpeed
        measureCurrentPage()
        guard let page = currentPage else { return }
        switch playback {
        case .playing:
            narrator.speak(page.text, from: playbackFraction, speed: speed)
        case .paused:
            narrator.stop()
            playback = .ready
        case .ready, .finished:
            break
        }
    }

    // Seeking: the slider moves freely while dragged, and reading restarts from that sentence on release.
    func didDragSlider(to fraction: Double) {
        isDraggingSlider = true
        playbackFraction = min(max(fraction, 0), 1)
    }

    func didReleaseSlider() {
        isDraggingSlider = false
        guard let page = currentPage else { return }
        narrator.speak(page.text, from: playbackFraction, speed: speed)
    }

    // Only enabled after the page was heard; the last page goes straight to the first question.
    func didTapNext() {
        guard case .listening(let index) = state, canGoNext else { return }
        narrator.stop()
        resetPlayback()
        if index + 1 < pages.count {
            state = .listening(pageIndex: index + 1)
            measureCurrentPage()
        } else {
            startQuestions()
        }
    }

    var nextButtonTitle: String {
        guard case .listening(let index) = state, index + 1 < pages.count else {
            return "Answer the questions"
        }
        return "Next"
    }

    func didLeaveStoryPage() {
        narrator.stop()
        if playback == .playing || playback == .paused {
            playback = .ready
        }
    }

    func dismissError() {
        errorMessage = nil
    }

    // Opens Ordering first, then Matching; a story without questions finishes immediately.
    private func startQuestions() {
        if ordering != nil {
            state = .ordering
        } else if matching != nil {
            state = .matching
        } else {
            finish()
        }
    }

    private var storyDuration: TimeInterval {
        guard let page = currentPage else { return 0 }
        return measuredDuration ?? narrator.estimatedDuration(of: page.text, speed: speed)
    }

    // Shows a word-count estimate first, then the real narration length once the narrator has measured it.
    private func measureCurrentPage() {
        measuring?.cancel()
        measuredDuration = nil
        guard let page = currentPage else { return }
        let text = page.text
        let speed = speed
        measuring = Task { [weak self, narrator] in
            let seconds = await narrator.measuredDuration(of: text, speed: speed)
            guard !Task.isCancelled, let self, self.currentPage?.text == text, self.speed == speed else { return }
            self.measuredDuration = seconds
        }
    }

    private static func timeText(_ seconds: TimeInterval) -> String {
        Duration.seconds(seconds.rounded()).formatted(.time(pattern: .minuteSecond))
    }

    // Updates play state and progress from the narrator; a failed narration still unlocks Next.
    private func handle(_ event: NarrationEvent) {
        switch event {
        case .started, .resumed:
            playback = .playing
        case .progress(let fraction):
            if !isDraggingSlider {
                playbackFraction = fraction
            }
        case .paused:
            if playback == .playing {
                playback = .paused
            }
        case .finished:
            playback = .finished
            playbackFraction = 1
            hasHeardPage = true
        case .failed(let message):
            playback = .ready
            errorMessage = message
            hasHeardPage = true
        }
    }

    private func resetPlayback() {
        playback = .ready
        playbackFraction = 0
        hasHeardPage = false
    }

    private var questionCount: Int {
        (ordering == nil ? 0 : 1) + (matching == nil ? 0 : 1)
    }

    // Data comes from the content repository: items without options are pages, suffixed items are the questions.
    private func load() {
        guard let exercise = content.exercise(id: exerciseId) else {
            state = .error("This story could not be found.")
            return
        }

        pages = exercise.items
            .filter { $0.options == nil }
            .map { Page(id: $0.id, text: $0.text ?? "", image: $0.image ?? "", audio: $0.audio ?? "") }

        if let item = exercise.items.first(where: { $0.id.hasSuffix(StoryItemSuffix.ordering) }) {
            ordering = OrderingViewModel(item: item) { [weak self] correct in
                self?.questionDone(correct: correct, next: .matching)
            }
        }

        if let question = exercise.items.first(where: { $0.id.hasSuffix(StoryItemSuffix.matching) }),
           let answers = exercise.items.first(where: { $0.id.hasSuffix(StoryItemSuffix.matchingAnswers) }) {
            matching = MatchingViewModel(question: question, answers: answers) { [weak self] correct in
                self?.questionDone(correct: correct, next: nil)
            }
        }

        if pages.isEmpty {
            startQuestions()
        } else {
            state = .listening(pageIndex: 0)
            measureCurrentPage()
        }
    }

    // Called when a question's Continue is tapped, which is only possible once it is answered correctly.
    private func questionDone(correct: Bool, next: State?) {
        solvedCount += 1
        if correct { correctFirstTime += 1 }
        if next == .matching, matching != nil {
            state = .matching
        } else {
            finish()
        }
    }

    // Every solved question counts, so retries still end on Great Job; saves the session and opens the completion screen.
    private func finish() {
        let total = max(questionCount, 1)
        let outcome = progress.finish(exerciseId: exerciseId, correct: solvedCount, total: total)
        state = .complete(allCorrectFirstTime: correctFirstTime == total)
        router.go(.completion(exerciseId: exerciseId, outcome: outcome))
    }

    // Stops narration and shows the shared "Leave this practice?" overlay.
    func didTapBack() {
        didLeaveStoryPage()
        router.presentLeavePractice()
    }
}
