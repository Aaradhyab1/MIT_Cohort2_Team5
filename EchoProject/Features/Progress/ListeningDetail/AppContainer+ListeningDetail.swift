import Foundation

// Builds the Listening progress ViewModel.
extension AppContainer {
    func makeListeningProgressViewModel() -> ListeningProgressViewModel {
        ListeningProgressViewModel(service: progressReports, router: router)
    }
}
