import Foundation

// Builds the splash screen's ViewModel.
extension AppContainer {
    func makeSplashViewModel() -> SplashViewModel {
        SplashViewModel(router: router)
    }
}
