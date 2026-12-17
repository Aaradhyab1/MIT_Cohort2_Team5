// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Sentences ViewModel with the content, live read-aloud listener, shared voice, progress and router.
extension AppContainer {
    func makeSentencesPracticeViewModel(exerciseId: String) -> SentencesPracticeViewModel {
        SentencesPracticeViewModel(
            exerciseId: exerciseId,
            content: content,
            reader: reader,
            voice: voice,
            progress: progress,
            router: router,
            picksRandomPassages: true
        )
    }
}
