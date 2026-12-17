// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the shared completion screen's ViewModel for an exercise and its result.
extension AppContainer {
    func makeCompletionViewModel(exerciseId: String, outcome: Outcome) -> CompletionViewModel {
        CompletionViewModel(exerciseId: exerciseId, outcome: outcome, content: content, router: router)
    }
}
