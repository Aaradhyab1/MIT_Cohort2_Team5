import Foundation

// Builds the child profile screen's ViewModel.
extension AppContainer {
    func makeChildProfileViewModel() -> ChildProfileViewModel {
        ChildProfileViewModel(router: router, profile: profile)
    }
}
