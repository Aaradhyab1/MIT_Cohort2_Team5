import Foundation
import Observation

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
    /// The story's real length with the app's voice, once measured. Until then the bar
    /// shows an estimate from the word count.
    private var measuredDuration: TimeInterval?
    private var measuring: Task<Void, Never>?

    private let content: any ContentRepository
    private let narrator: any StoryNarrationService
    private let progress: any ProgressRepository
    private let router: AppRouter
    private var correctFirstTime = 0
    /// Questions the child finished. A question can only be finished once it is answered
    /// correctly (Continue appears only then), so retries along the way don't lower this.
    private var solvedCount = 0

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

    // MARK: - Shown on screen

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

    /// Next appears once the page has been heard to the end (or the sound failed).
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

    // MARK: - User actions

    /// The round button on the audio bar: play, pause, resume or listen again.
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

    /// A new speed applies straight away, from the sentence being read.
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

    func didDragSlider(to fraction: Double) {
        isDraggingSlider = true
        playbackFraction = min(max(fraction, 0), 1)
    }

    /// Letting go of the slider reads on from the sentence under the thumb.
    func didReleaseSlider() {
        isDraggingSlider = false
        guard let page = currentPage else { return }
        narrator.speak(page.text, from: playbackFraction, speed: speed)
    }

    func didTapNext() {
        guard case .listening(let index) = state, canGoNext else { return }
        narrator.stop()
        resetPlayback()
        if index + 1 < pages.count {
            state = .listening(pageIndex: index + 1)
            measureCurrentPage()
        } else {
            // The story is over: go straight to the first question.
            startQuestions()
        }
    }

    /// Title of the button under the story: "Next" between pages,
    /// "Answer the questions" on the last page.
    var nextButtonTitle: String {
        guard case .listening(let index) = state, index + 1 < pages.count else {
            return "Answer the questions"
        }
        return "Next"
    }

    /// Called when the story page goes away (back button, or moving on).
    func didLeaveStoryPage() {
        narrator.stop()
        if playback == .playing || playback == .paused {
            playback = .ready
        }
    }

    func dismissError() {
        errorMessage = nil
    }

    private func startQuestions() {
        if ordering != nil {
            state = .ordering
        } else if matching != nil {
            state = .matching
        } else {
            finish()
        }
    }

    // MARK: - Private

    private var storyDuration: TimeInterval {
        guard let page = currentPage else { return 0 }
        return measuredDuration ?? narrator.estimatedDuration(of: page.text, speed: speed)
    }

    /// Measures how long the current page really takes to read, for the audio bar.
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

        // Before you start already explains the story, so it opens on the first page.
        if pages.isEmpty {
            startQuestions()
        } else {
            state = .listening(pageIndex: 0)
            measureCurrentPage()
        }
    }

    private func questionDone(correct: Bool, next: State?) {
        solvedCount += 1
        if correct { correctFirstTime += 1 }
        if next == .matching, matching != nil {
            state = .matching
        } else {
            finish()
        }
    }

    /// Saves the score and opens the shared completion screen.
    private func finish() {
        let total = max(questionCount, 1)
        // The feedback rewards getting there: all questions solved is Great Job, even if
        // some took more than one try.
        let outcome = progress.finish(exerciseId: exerciseId, correct: solvedCount, total: total)
        state = .complete(allCorrectFirstTime: correctFirstTime == total)
        router.go(.completion(exerciseId: exerciseId, outcome: outcome))
    }

    /// Back button: stops the narration and opens the shared "Leave this practice?" overlay.
    func didTapBack() {
        didLeaveStoryPage()
        router.presentLeavePractice()
    }
}
