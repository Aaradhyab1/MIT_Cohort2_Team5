import Foundation

/// ViewModel factory for the parent Profile screen.
extension AppContainer {
    func makeProfileOverviewViewModel() -> ProfileOverviewViewModel {
        ProfileOverviewViewModel(profile: profile, content: content, progress: progress, router: router)
    }
}
