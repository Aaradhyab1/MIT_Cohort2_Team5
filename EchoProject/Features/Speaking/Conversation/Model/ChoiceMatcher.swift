// Foundation: Apple's base library of common types and utilities.
import Foundation

// Finds which offered choice the child said in a free sentence; none or two choices means ask again.
enum ChoiceMatcher {
    static let similarityNeeded = 0.75

    static func choice(in heard: String, from choices: [ConversationChoice]) -> ConversationChoice? {
        let heardWords = PronunciationScorer.words(in: heard).map(singular)
        let said = choices.filter { choice in
            let choiceWords = PronunciationScorer.words(in: choice.label).map(singular)
            return choiceWords.allSatisfy { choiceWord in
                heardWords.contains { matches($0, choiceWord) }
            }
        }
        return said.count == 1 ? said.first : nil
    }

    // Long words allow a small mishearing, short words must match exactly.
    private static func matches(_ heardWord: String, _ choiceWord: String) -> Bool {
        if heardWord == choiceWord { return true }
        guard choiceWord.count > 4 else { return false }
        return PronunciationScorer.similarity(heardWord, choiceWord) >= similarityNeeded
    }

    private static func singular(_ word: String) -> String {
        if word.count > 4, word.hasSuffix("ies") { return String(word.dropLast(3)) + "y" }
        if word.count > 3, word.hasSuffix("s"), !word.hasSuffix("ss") { return String(word.dropLast()) }
        return word
    }
}
