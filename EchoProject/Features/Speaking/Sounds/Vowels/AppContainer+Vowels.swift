import Foundation

/// ViewModel factory for every Speaking — Sounds exercise (vowel, consonant, syllable, pattern).
extension AppContainer {
    func makeVowelPracticeViewModel(exerciseId: String) -> VowelPracticeViewModel {
        VowelPracticeViewModel(exerciseId: exerciseId, friends: SoundFriend.friends(for: exerciseId), recording: recording, vowelCheck: vowelCheck, voice: voice,
                               progress: progress, router: router)
    }
}
