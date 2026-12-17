// Foundation: Apple's base library of common types and utilities.
import Foundation

// Works out an exercise's real round count and an estimated duration from its content, for the pills.
struct ExercisePlan: Equatable {
    let rounds: Int
    let roundWord: String
    let minutes: Int

    var roundsText: String { "\(rounds) \(roundWord)" }
    var minutesText: String { "\(minutes) min" }

    init(exercise: Exercise, rounds override: Int? = nil) {
        let items = exercise.items
        let questions = items.filter {
            $0.id.hasSuffix(StoryItemSuffix.ordering) || $0.id.hasSuffix(StoryItemSuffix.matching)
        }
        let storyPages = items.filter { item in
            !item.id.hasSuffix(StoryItemSuffix.ordering)
                && !item.id.hasSuffix(StoryItemSuffix.matching)
                && !item.id.hasSuffix(StoryItemSuffix.matchingAnswers)
        }

        let rounds: Int
        let word: String
        let seconds: Double
        switch exercise.type {
        case .listenAndRespond:
            rounds = override ?? items.count
            word = "sounds"
            seconds = Double(rounds) * 12
        case .oddOneOut:
            rounds = override ?? items.count
            word = "rounds"
            seconds = Double(rounds) * 20
        case .pictureChoice:
            rounds = override ?? items.count
            word = "sounds"
            seconds = Double(rounds) * 15
        case .storyPlayer:
            rounds = override ?? questions.count
            word = "questions"
            let narration = storyPages.reduce(0.0) { $0 + StoryText.estimatedDuration(of: $1.text ?? "") + 4 }
            seconds = narration + Double(rounds) * 40
        case .ordering, .matching:
            rounds = override ?? items.count
            word = "rounds"
            seconds = Double(rounds) * 45
        case .listenAndRecord:
            rounds = override ?? items.count
            let isWords = exercise.levelId == "speaking.words"
            word = isWords ? "words" : "sounds"
            seconds = Double(rounds) * (isWords ? 20 : 40)
        case .readAlong:
            rounds = override ?? items.count
            word = Self.readingWord(for: exercise.id)
            seconds = items.prefix(rounds).reduce(0.0) { $0 + Self.readingSeconds($1.text) * 1.5 + 12 }
        case .conversation:
            rounds = override ?? items.count
            word = "questions"
            seconds = 20 + Double(rounds) * 25
        }

        self.rounds = rounds
        self.roundWord = rounds == 1 ? String(word.dropLast()) : word
        self.minutes = max(1, Int((seconds / 60).rounded(.up)))
    }

    private static func readingSeconds(_ text: String?) -> Double {
        let words = text?.split(whereSeparator: \.isWhitespace).count ?? 0
        return Double(words) / 1.2
    }

    private static func readingWord(for exerciseId: String) -> String {
        if exerciseId.hasSuffix("phrases") { return "phrases" }
        if exerciseId.hasSuffix("paragraphs") { return "paragraphs" }
        return "sentences"
    }
}
