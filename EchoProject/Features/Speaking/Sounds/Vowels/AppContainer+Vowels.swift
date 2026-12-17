// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the sound-friend practice for every Sounds exercise, picking that exercise's friends.
extension AppContainer {
    func makeVowelPracticeViewModel(exerciseId: String) -> VowelPracticeViewModel {
        VowelPracticeViewModel(exerciseId: exerciseId, friends: SoundFriend.friends(for: exerciseId), recording: recording, vowelCheck: vowelCheck, voice: voice,
                               progress: progress, router: router)
    }
}
