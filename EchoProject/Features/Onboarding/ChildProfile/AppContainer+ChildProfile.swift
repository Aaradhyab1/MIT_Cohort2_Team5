// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the child profile screen's ViewModel.
extension AppContainer {
    func makeChildProfileViewModel() -> ChildProfileViewModel {
        ChildProfileViewModel(router: router, profile: profile)
    }
}
