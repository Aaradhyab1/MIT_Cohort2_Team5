// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Odd Sound Out ViewModel.
extension AppContainer {
    func makeOddOneOutViewModel(exerciseId: String) -> OddOneOutViewModel {
        OddOneOutViewModel(exerciseId: exerciseId, content: content, voice: voice, progress: progress, router: router)
    }
}
