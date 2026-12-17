import Foundation

// Builds the leave overlay's ViewModel.
extension AppContainer {
    func makeLeavePracticeViewModel() -> LeavePracticeViewModel {
        LeavePracticeViewModel(audio: audio, router: router)
    }
}
