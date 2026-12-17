// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Level 4 hub ViewModel with the content, progress and router it needs.
extension AppContainer {
    func makeComprehensionHubViewModel() -> ComprehensionHubViewModel {
        ComprehensionHubViewModel(content: content, progress: progress, router: router)
    }
}
