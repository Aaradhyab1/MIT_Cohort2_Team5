import Foundation

// Builds the Speaking progress ViewModel.
extension AppContainer {
    func makeSpeakingProgressViewModel() -> SpeakingProgressViewModel {
        SpeakingProgressViewModel(service: progressReports, router: router)
    }
}
