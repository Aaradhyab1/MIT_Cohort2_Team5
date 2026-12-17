// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Progress tab's overview ViewModel.
extension AppContainer {
    func makeProgressOverviewViewModel() -> ProgressOverviewViewModel {
        ProgressOverviewViewModel(service: progressReports, router: router)
    }
}
