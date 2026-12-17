// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Lists one collection's exercises with their progress; tapping a card opens its How to play screen.
@Observable
@MainActor
final class ExerciseCollectionViewModel {
    struct Row: Identifiable {
        let id: String
        let title: String
        let illustration: String
        let completed: Int
        let target: Int

        var progressValue: Double { target > 0 ? Double(completed) / Double(target) : 0 }
        var progressText: String { "\(completed) / \(target)" }
    }

    let title: String
    var softensArtwork: Bool { levelId == "listening.comprehension" }
    private let levelId: String
    private let content: any ContentRepository
    private let progress: any ProgressRepository
    private let router: AppRouter

    init(
        levelId: String,
        collection: String,
        content: any ContentRepository,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        self.title = collection
        self.levelId = levelId
        self.content = content
        self.progress = progress
        self.router = router
    }

    var rows: [Row] {
        content.exercises(inLevel: levelId)
            .filter { $0.collection == title }
            .map { exercise in
                let p = progress.progress(for: exercise.id)
                return Row(
                    id: exercise.id,
                    title: exercise.title,
                    illustration: exercise.illustration,
                    completed: p.completedCount,
                    target: p.targetCount
                )
            }
    }

    func rowTapped(_ row: Row) {
        router.go(.beforeYouStart(exerciseId: row.id))
    }

    func backTapped() {
        router.back()
    }
}
