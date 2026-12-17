// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the How to play screen's ViewModel for one exercise.
extension AppContainer {
    func makeBeforeYouStartViewModel(exerciseId: String) -> BeforeYouStartViewModel {
        BeforeYouStartViewModel(exerciseId: exerciseId, content: content, router: router)
    }
}
