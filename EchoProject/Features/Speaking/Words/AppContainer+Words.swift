// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the Words ViewModel with the content, recorder, speech recogniser, shared voice, progress and router.
extension AppContainer {
    func makeWordsPracticeViewModel(exerciseId: String) -> WordsPracticeViewModel {
        WordsPracticeViewModel(exerciseId: exerciseId, content: content, recording: recording,
                               speech: speech, voice: voice, progress: progress, router: router)
    }
}
