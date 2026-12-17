import Foundation

// Builds the Settings ViewModel.
extension AppContainer {
    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(profile: profile, progress: progress, router: router)
    }
}
