// Foundation: Apple's base library of common types and utilities.
import Foundation

// Scores a reading as exactly matched words out of the passage's words.
enum ReadingAccuracy {
    static func words(in text: String) -> [String] {
        PronunciationScorer.words(in: text)
    }

    static func correctWords(expected: [String], heard: [HeardWord]) -> Int {
        guard !expected.isEmpty, !heard.isEmpty else { return 0 }
        return ReadingTracker.aligned(expected, heard: heard).matched.count
    }

    static func correctWords(expected: [String], heard: [String]) -> Int {
        correctWords(expected: expected, heard: heard.map { HeardWord(options: [$0]) })
    }

    static func percent(correct: Int, total: Int) -> Int {
        guard total > 0 else { return 0 }
        return Int((Double(min(correct, total)) / Double(total) * 100).rounded())
    }
}

// Turns the accuracy percent into the completion title, message and whether Try again is offered.
enum AccuracyTier: Equatable, CaseIterable {
    case keepTrying
    case almostThere
    case greatJob
    case amazing

    init(percent: Int) {
        switch percent {
        case ..<40: self = .keepTrying
        case ..<70: self = .almostThere
        case ..<90: self = .greatJob
        default: self = .amazing
        }
    }

    var title: String {
        switch self {
        case .keepTrying: "Keep trying!"
        case .almostThere: "Almost there!"
        case .greatJob: "Great job!"
        case .amazing: "Amazing!"
        }
    }

    var message: String {
        switch self {
        case .keepTrying: "Let's practise together."
        case .almostThere: "A little more practice and you'll get there!"
        case .greatJob: "You're doing really well!"
        case .amazing: "You did a wonderful job!"
        }
    }

    var offersTryAgain: Bool { self != .amazing }
}

// One passage's result: correct and total words, shown on the completion screen.
struct SentencesResult: Equatable {
    let correctWords: Int
    let totalWords: Int

    var percent: Int { ReadingAccuracy.percent(correct: correctWords, total: totalWords) }
    var tier: AccuracyTier { AccuracyTier(percent: percent) }
    var fraction: Double { Double(percent) / 100 }
}
