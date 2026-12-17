// Foundation: Apple's base library of common types and utilities.
import Foundation

// One tappable word: what is shown, what should be said, and how to say it for the help sheet.
struct ReadingWord: Identifiable, Hashable {
    let id: Int
    let text: String
    let spoken: String
    let syllables: String
}

// A passage built from an ExerciseItem; each option gives one word's syllables.
struct ReadingPassage: Identifiable, Hashable {
    let id: String
    let words: [ReadingWord]

    init(item: ExerciseItem) {
        id = item.id
        let syllables = Dictionary(
            (item.options ?? []).map { ($0.id.lowercased(), $0.label) },
            uniquingKeysWith: { first, _ in first }
        )
        let pieces = (item.text ?? "").split(separator: " ").map(String.init)
        words = pieces.enumerated().map { index, piece in
            let spoken = PronunciationScorer.normalized(piece)
            return ReadingWord(
                id: index,
                text: piece,
                spoken: spoken,
                syllables: syllables[spoken] ?? spoken.uppercased()
            )
        }
    }

    func text(from index: Int) -> String {
        words.dropFirst(index).map(\.text).joined(separator: " ")
    }
}
