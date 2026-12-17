// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Speaking progress ViewModel.
extension AppContainer {
    func makeSpeakingProgressViewModel() -> SpeakingProgressViewModel {
        SpeakingProgressViewModel(service: progressReports, router: router)
    }
}
