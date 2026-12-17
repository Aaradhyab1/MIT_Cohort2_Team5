// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Steps through the Quick Check questions, stores the answers and opens the result.
@Observable
@MainActor
final class QuickCheckViewModel {
    static let demoRecommendedLevel = 3

    let questions: [QuickCheckQuestion]

    private(set) var currentIndex = 0
    private(set) var answers: [String: QuickCheckAnswer] = [:]
    private(set) var selectedChoices: Set<String> = []

    private let router: AppRouter
    private let profile: any ProfileRepository
    private let advanceDelay: Duration
    private var advanceTask: Task<Void, Never>?

    init(
        router: AppRouter,
        content: any ContentRepository,
        profile: any ProfileRepository,
        advanceDelay: Duration = .milliseconds(350)
    ) {
        self.router = router
        self.profile = profile
        self.advanceDelay = advanceDelay
        questions = content.quickCheckQuestions()
    }

    var currentQuestion: QuickCheckQuestion? {
        questions.indices.contains(currentIndex) ? questions[currentIndex] : nil
    }

    var questionNumberText: String {
        "Question \(currentIndex + 1) of \(questions.count)"
    }

    var currentAnswer: QuickCheckAnswer? {
        currentQuestion.flatMap { answers[$0.id] }
    }

    func label(for answer: QuickCheckAnswer) -> String {
        switch answer {
        case .often: "Often"
        case .sometimes: "Sometimes"
        case .never: "Never"
        }
    }

    func isChoiceSelected(_ choice: String) -> Bool {
        selectedChoices.contains(choice)
    }

    func didSelect(_ answer: QuickCheckAnswer) {
        guard let question = currentQuestion else { return }
        answers[question.id] = answer

        advanceTask?.cancel()
        let delay = advanceDelay
        advanceTask = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            self?.goToNextQuestion()
        }
    }

    func didToggleChoice(_ choice: String) {
        if selectedChoices.contains(choice) {
            selectedChoices.remove(choice)
        } else {
            selectedChoices.insert(choice)
        }
    }

    func didTapBack() {
        advanceTask?.cancel()
        if currentIndex > 0 {
            currentIndex -= 1
        } else {
            router.back()
        }
    }

    func goToNextQuestion() {
        if currentIndex + 1 < questions.count {
            currentIndex += 1
        } else {
            finish()
        }
    }

    // Saves the answers with the recommended level (a fixed demo level for now) and opens the result screen.
    private func finish() {
        profile.saveQuickCheck(QuickCheckResult(answers: answers, recommendedLevel: Self.demoRecommendedLevel))
        router.go(.quickCheckResult)
    }
}
