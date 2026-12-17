// Foundation: Apple's base library of common types and utilities.
import Foundation

// How close a spoken word was: correct, close or incorrect.
enum WordVerdict: Equatable {
    case correct
    case close
    case incorrect
}

// Compares recognised speech with the target word, leniently, since children's speech is often recognised imperfectly.
enum PronunciationScorer {
    static let correctThreshold = 0.75
    static let closeThreshold = 0.4

    static func words(in text: String) -> [String] {
        let cleaned = String(text.lowercased().map { character in
            character.isLetter || character.isNumber || character == "'" ? character : " "
        })
        return cleaned.split(separator: " ").map { spelledOut(String($0)) }
    }

    static func normalized(_ text: String) -> String {
        words(in: text).joined(separator: " ")
    }

    static func similarity(_ first: String, _ second: String) -> Double {
        let longest = max(first.count, second.count)
        guard longest > 0 else { return 1 }
        return 1 - Double(editDistance(first, second)) / Double(longest)
    }

    static func editDistance(_ first: String, _ second: String) -> Int {
        let a = Array(first)
        let b = Array(second)
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }

        var previousRow = Array(0...b.count)
        for i in 1...a.count {
            var currentRow = [i] + Array(repeating: 0, count: b.count)
            for j in 1...b.count {
                let swapCost = a[i - 1] == b[j - 1] ? 0 : 1
                currentRow[j] = min(
                    previousRow[j] + 1,
                    currentRow[j - 1] + 1,
                    previousRow[j - 1] + swapCost
                )
            }
            previousRow = currentRow
        }
        return previousRow[b.count]
    }

    static func judge(heard: String, accepted: [String]) -> WordVerdict {
        let heardWords = words(in: heard)
        guard !heardWords.isEmpty else { return .incorrect }
        let heardWhole = heardWords.joined(separator: " ")

        var best = 0.0
        for answer in accepted.map(normalized) where !answer.isEmpty {
            guard heardWords.count == words(in: answer).count else { continue }
            best = max(best, similarity(heardWhole, answer))
        }

        if best >= correctThreshold { return .correct }
        if best >= closeThreshold { return .close }
        return .incorrect
    }

    private static let numberWords = [
        "0": "zero", "1": "one", "2": "two", "3": "three", "4": "four", "5": "five",
        "6": "six", "7": "seven", "8": "eight", "9": "nine", "10": "ten"
    ]

    private static func spelledOut(_ word: String) -> String {
        numberWords[word] ?? word
    }
}
