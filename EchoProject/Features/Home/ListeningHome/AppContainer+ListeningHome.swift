// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Listening home ViewModel, including the progress engine used for level suggestions.
extension AppContainer {
    func makeListeningHomeViewModel() -> ListeningHomeViewModel {
        ListeningHomeViewModel(
            content: content, profile: profile, progress: progress,
            engine: SessionProgressEngine(content: content, progress: progress),
            router: router
        )
    }
}
