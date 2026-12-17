// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the leave overlay's ViewModel.
extension AppContainer {
    func makeLeavePracticeViewModel() -> LeavePracticeViewModel {
        LeavePracticeViewModel(audio: audio, router: router)
    }
}
