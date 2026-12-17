// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the parent profile ViewModel.
extension AppContainer {
    func makeProfileOverviewViewModel() -> ProfileOverviewViewModel {
        ProfileOverviewViewModel(profile: profile, content: content, progress: progress, router: router)
    }
}
