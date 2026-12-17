import Foundation

// Builds the Quick Check ViewModel with its questions from the content data.
extension AppContainer {
    func makeQuickCheckViewModel() -> QuickCheckViewModel {
        QuickCheckViewModel(router: router, content: content, profile: profile)
    }
}
