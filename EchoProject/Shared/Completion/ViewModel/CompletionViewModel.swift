// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Picks the completion title, message and art from the outcome; Continue goes home, Try again restarts the exercise.
@Observable
@MainActor
final class CompletionViewModel {
    let outcome: Outcome
    let artwork: CompletionArtwork
    var friendImages: [String] { artwork.images }

    private let exerciseId: String
    private let router: AppRouter

    init(exerciseId: String, outcome: Outcome, content: any ContentRepository, router: AppRouter) {
        self.exerciseId = exerciseId
        self.outcome = outcome
        self.router = router
        let levelId = content.exercise(id: exerciseId)?.levelId
        self.artwork = CompletionArtwork.artwork(exerciseId: exerciseId, levelId: levelId, outcome: outcome)
    }

    var title: String {
        switch outcome {
        case .greatJob: return "Great Job!"
        case .almostThere: return "Almost There!"
        case .keepPractising: return "Exercise Completed"
        }
    }

    var message: String {
        switch outcome {
        case .greatJob: return "You did really well.\nKeep it up!"
        case .almostThere: return "You’re doing great!\nKeep going!"
        case .keepPractising: return "You're getting better! Keep it up!"
        }
    }

    var symbol: String { "checkmark.seal.fill" }

    var primaryTitle: String {
        outcome == .keepPractising ? "Back to Home" : "Continue"
    }

    var showsTryAgain: Bool {
        outcome == .almostThere
    }

    func primaryTapped() {
        router.popToRoot()
    }

    // Pops the completion screen and the old game, then pushes a fresh game.
    func tryAgainTapped() {
        router.back()
        router.back()
        router.go(.exercise(exerciseId: exerciseId))
    }
}
