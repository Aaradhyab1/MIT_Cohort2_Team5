// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Placeholder logic: back opens the leave overlay, Finish saves a demo score and opens the completion screen.
@Observable
@MainActor
final class SoundsPracticeViewModel {
    let title: String

    private let exerciseId: String
    private let progress: any ProgressRepository
    private let router: AppRouter

    init(
        exerciseId: String,
        content: any ContentRepository,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        self.exerciseId = exerciseId
        self.title = content.exercise(id: exerciseId)?.title ?? "Exercise"
        self.progress = progress
        self.router = router
    }

    func didTapBack() {
        router.presentLeavePractice()
    }

    func didTapFinishDemo() {
        let outcome = progress.finish(exerciseId: exerciseId, correct: 1, total: 1)
        router.go(.completion(exerciseId: exerciseId, outcome: outcome))
    }
}
