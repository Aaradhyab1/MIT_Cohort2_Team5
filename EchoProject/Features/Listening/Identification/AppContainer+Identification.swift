// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Identification game's ViewModel.
extension AppContainer {
    func makePictureChoiceViewModel(exerciseId: String) -> PictureChoiceViewModel {
        PictureChoiceViewModel(exerciseId: exerciseId, content: content, audio: audio, progress: progress, router: router)
    }
}
