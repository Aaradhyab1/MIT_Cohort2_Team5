// Foundation: Apple's base library of common types and utilities.
import Foundation

// Uses the rounds a game actually plays, for games that pick only some of their items.
extension ExercisePlan {
    static func played(_ exercise: Exercise) -> ExercisePlan {
        let rounds: Int?
        if exercise.id == "sounds.vowel" {
            rounds = SoundFriend.vowelFriends.count
        } else if exercise.levelId == "speaking.words" {
            rounds = min(exercise.items.count, WordsPracticeViewModel.wordsPerSession)
        } else {
            rounds = nil
        }
        return ExercisePlan(exercise: exercise, rounds: rounds)
    }
}
