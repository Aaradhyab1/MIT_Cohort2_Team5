// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the story player ViewModel; it also creates the Ordering and Matching question ViewModels itself.
extension AppContainer {
    func makeStoryPlayerViewModel(exerciseId: String) -> StoryPlayerViewModel {
        StoryPlayerViewModel(
            exerciseId: exerciseId,
            content: content,
            narrator: narrator,
            progress: progress,
            router: router
        )
    }
}
