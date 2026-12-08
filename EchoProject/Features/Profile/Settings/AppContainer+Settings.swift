import Foundation

/// ViewModel factory for the parent Settings screen.
extension AppContainer {
    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(profile: profile, progress: progress, router: router)
    }
}
