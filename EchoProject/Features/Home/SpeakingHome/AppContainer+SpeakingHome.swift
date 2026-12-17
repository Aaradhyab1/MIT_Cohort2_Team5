import Foundation

// Builds the Speaking home ViewModel.
extension AppContainer {
    func makeSpeakingHomeViewModel() -> SpeakingHomeViewModel {
        SpeakingHomeViewModel(content: content, progress: progress, router: router)
    }
}
