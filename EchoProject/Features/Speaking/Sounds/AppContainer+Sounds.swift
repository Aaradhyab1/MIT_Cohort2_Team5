// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the placeholder Sounds ViewModel used by exercises without a real game yet.
extension AppContainer {
    func makeSoundsPracticeViewModel(exerciseId: String) -> SoundsPracticeViewModel {
        SoundsPracticeViewModel(exerciseId: exerciseId, content: content, progress: progress, router: router)
    }
}
