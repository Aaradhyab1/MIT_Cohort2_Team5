// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Detection game's ViewModel.
extension AppContainer {
    func makeListenAndRespondViewModel(exerciseId: String) -> ListenAndRespondViewModel {
        ListenAndRespondViewModel(
            exerciseId: exerciseId,
            content: content,
            audio: audio,
            progress: progress,
            router: router
        )
    }
}
