// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Quick Check result ViewModel.
extension AppContainer {
    func makeQuickCheckResultViewModel() -> QuickCheckResultViewModel {
        QuickCheckResultViewModel(router: router, content: content, profile: profile)
    }
}
