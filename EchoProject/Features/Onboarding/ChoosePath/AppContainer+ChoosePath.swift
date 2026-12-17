// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Choose your path ViewModel.
extension AppContainer {
    func makeChoosePathViewModel() -> ChoosePathViewModel {
        ChoosePathViewModel(router: router, content: content, profile: profile)
    }
}
