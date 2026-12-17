// Foundation: Apple's base library of common types and utilities.
import Foundation

// Hardcoded sample content for this release; only repositories read it, never Views or ViewModels.
enum DummyData {
    static let levels: [Level] = listeningLevels + speakingLevels
    static let exercises: [Exercise] = listeningExercises + speakingExercises
}

// Small builders that turn plain values into ExerciseItems for each game type.
extension DummyData {
    static func listenItem(_ id: String, sound: String) -> ExerciseItem {
        ExerciseItem(
            id: id,
            prompt: "Did you hear it?",
            audio: "snd_\(sound)",
            image: "img_\(sound)"
        )
    }

    static func oddOneOutItem(_ id: String, prompt: String, odd: EchoCharacter) -> ExerciseItem {
        let friends: [EchoCharacter] = [.mia, .leo, .zoe]
        return ExerciseItem(
            id: id,
            prompt: prompt,
            options: friends.map { friend in
                Option(
                    id: friend.rawValue,
                    label: friend.rawValue.capitalized,
                    audio: "snd_\(id)_\(friend.rawValue)",
                    speaker: friend
                )
            },
            correctOptionId: odd.rawValue
        )
    }

    static func pictureItem(_ id: String, answer: String, choices: [String],
                            prompt: String = "Which one did you hear?",
                            sounds: [String: String] = [:]) -> ExerciseItem {
        ExerciseItem(
            id: id,
            prompt: prompt,
            audio: "snd_\(sounds[answer] ?? answer)",
            options: choices.map {
                Option(id: $0, label: $0.capitalized, image: "img_\($0)", audio: "snd_\(sounds[$0] ?? $0)")
            },
            correctOptionId: answer
        )
    }

    static func recordItem(_ id: String, text: String) -> ExerciseItem {
        ExerciseItem(
            id: id,
            prompt: "Listen, then say it",
            audio: "snd_\(id)",
            image: "img_\(id)",
            text: text,
            speaker: .echo
        )
    }
}
