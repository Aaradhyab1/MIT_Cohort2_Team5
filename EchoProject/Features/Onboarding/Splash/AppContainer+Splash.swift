// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the splash screen's ViewModel.
extension AppContainer {
    func makeSplashViewModel() -> SplashViewModel {
        SplashViewModel(router: router)
    }
}
