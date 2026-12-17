// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Listening progress ViewModel.
extension AppContainer {
    func makeListeningProgressViewModel() -> ListeningProgressViewModel {
        ListeningProgressViewModel(service: progressReports, router: router)
    }
}
