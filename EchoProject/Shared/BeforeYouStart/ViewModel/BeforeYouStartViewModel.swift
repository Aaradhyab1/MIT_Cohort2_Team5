// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Fills the How to play screen from the exercise's content and opens the game when Start is tapped.
@Observable
@MainActor
final class BeforeYouStartViewModel {
    let eyebrow: String
    let title: String
    let summary: String
    let illustration: String
    let metaPills: [String]
    let steps: [ExerciseInstructions.Step]

    private let exerciseId: String
    private let router: AppRouter

    init(exerciseId: String, content: any ContentRepository, router: AppRouter) {
        self.exerciseId = exerciseId
        self.router = router

        guard let exercise = content.exercise(id: exerciseId) else {
            eyebrow = ""
            title = "Exercise not found"
            summary = ""
            illustration = ""
            metaPills = []
            steps = []
            return
        }

        if let level = content.level(id: exercise.levelId) {
            eyebrow = "LEVEL \(level.order) · \(level.title.uppercased())"
        } else {
            eyebrow = ""
        }
        title = exercise.title
        summary = exercise.summary
        illustration = exercise.illustration

        let plan = ExercisePlan.played(exercise)
        metaPills = [plan.minutesText, plan.roundsText]
        steps = ExerciseInstructions.forExercise(exercise).steps
    }

    // Start pushes the exercise; Leave on that exercise later pops back past this screen too.
    func start() {
        router.go(.exercise(exerciseId: exerciseId))
    }
}
