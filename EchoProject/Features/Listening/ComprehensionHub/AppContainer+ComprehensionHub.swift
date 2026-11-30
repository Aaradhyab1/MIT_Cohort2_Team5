import Foundation

/// ViewModel factory for the Level 4 "Sound Comprehension" category screen.
extension AppContainer {
    func makeComprehensionHubViewModel() -> ComprehensionHubViewModel {
        ComprehensionHubViewModel(content: content, progress: progress, router: router)
    }
}
