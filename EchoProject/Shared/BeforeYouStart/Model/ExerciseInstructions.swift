// Foundation: Apple's base library of common types and utilities.
import Foundation

// The numbered How to play steps for each game type.
struct ExerciseInstructions {
    // One numbered step: a short title and a detail line.
    struct Step: Identifiable, Hashable {
        let number: Int
        let title: String
        let detail: String
        var id: Int { number }
    }

    let steps: [Step]
    let itemWord: String

    static func forType(_ type: ExerciseType) -> ExerciseInstructions {
        switch type {
        case .listenAndRespond:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Play the sound", "Tap play and listen closely."),
                    ("Did you hear it?", "Tap I Heard It or I Didn't Hear It. Every honest answer counts.")
                ]),
                itemWord: "sounds"
            )
        case .oddOneOut:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Listen to each friend", "Tap Start. Mia, Leo and Zoe each make a sound."),
                    ("Find the different one", "Tap the friend whose sound was different.")
                ]),
                itemWord: "rounds"
            )
        case .pictureChoice:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Hear each sound", "Tap each picture to hear its sound, then start the exercise."),
                    ("Play the sound", "Tap play. You can replay it as often as you like."),
                    ("Tap the picture", "Tap the picture that made the sound.")
                ]),
                itemWord: "sounds"
            )
        case .storyPlayer:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Listen to each page", "Tap play to hear the page, then tap Next."),
                    ("Put the story in order", "Drag each picture to the number it happened."),
                    ("Match who did what", "Draw a line from each character to what they did.")
                ]),
                itemWord: "rounds"
            )
        case .ordering:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Listen to the story", "Listen to what happens, as often as you like."),
                    ("Put it in order", "Drag each picture to the number it happened.")
                ]),
                itemWord: "rounds"
            )
        case .matching:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Listen", "Listen to the story, as often as you like."),
                    ("Match who did what", "Draw a line from each character to what they did.")
                ]),
                itemWord: "rounds"
            )
        case .listenAndRecord:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Listen first", "Tap play to hear the word."),
                    ("Say it out loud", "Tap Record and say the word."),
                    ("Get help if you need it", "Tap Hear pronunciation, then try again or continue.")
                ]),
                itemWord: "words"
            )
        case .readAlong:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Read it out loud", "Tap the microphone and read, one word at a time."),
                    ("Watch the words", "Words turn green when said right and red when not."),
                    ("Tap a word", "Tap any word to hear how it is said.")
                ]),
                itemWord: "reads"
            )
        case .conversation:
            return ExerciseInstructions(
                steps: makeSteps([
                    ("Listen to the shopkeeper", "She asks a question and names the choices, like chocolate, vanilla or strawberry."),
                    ("Say your choice", "The microphone turns on by itself. Say one of the choices; it stops when it hears you."),
                    ("Get your ice cream", "Pick a flavour, a cup or cone, and a topping to see your ice cream on the counter.")
                ]),
                itemWord: "turns"
            )
        }
    }

    static func forExercise(_ exercise: Exercise) -> ExerciseInstructions {
        if exercise.id == "conversation.doctor-visit" {
            return ExerciseInstructions(steps: doctorSteps, itemWord: "turns")
        }
        if exercise.id == "conversation.new-friend" {
            return ExerciseInstructions(steps: newFriendSteps, itemWord: "turns")
        }
        if exercise.levelId == "speaking.sounds" {
            return ExerciseInstructions(steps: soundFriendSteps, itemWord: "sounds")
        }
        return forType(exercise.type)
    }

    private static let doctorSteps = makeSteps([
        ("Listen to the doctor", "Doctor Mia asks a question with 2 or 3 choices."),
        ("Say your choice", "The microphone turns on by itself."),
        ("Get your sticker", "Answer all her questions to finish.")
    ])

    private static let newFriendSteps = makeSteps([
        ("Listen to your new friend", "Mia asks about you, with 2 or 3 choices."),
        ("Say your choice", "The microphone turns on by itself."),
        ("Make a plan", "Answer all her questions to plan your playdate.")
    ])

    private static let soundFriendSteps = makeSteps([
        ("Meet a sound friend", "Tap play to hear the sound your friend makes, like “mmm” for Cow."),
        ("Say it 3 times", "Tap the microphone and copy the sound. Each good try moves your friend one step closer to home."),
        ("Collect stars", "Every good try lights up a star. Bring all 3 friends home to finish.")
    ])

    private static func makeSteps(_ pairs: [(String, String)]) -> [Step] {
        var steps: [Step] = []
        for (index, pair) in pairs.enumerated() {
            steps.append(Step(number: index + 1, title: pair.0, detail: pair.1))
        }
        return steps
    }
}
