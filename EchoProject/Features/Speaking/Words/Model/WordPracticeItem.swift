// Foundation: Apple's base library of common types and utilities.
import Foundation

// One sound chip of a word and what the voice says for it.
struct WordPart: Equatable {
    
    let chip: String
    
    let sound: String?
}

// One word to practise, built from an ExerciseItem: its sound parts and accepted answers.
struct WordPracticeItem: Identifiable, Equatable {
    
    let id: String
    
    let word: String
    
    let parts: [WordPart]
    
    let hint: String

    let acceptedAnswers: [String]

    init(_ item: ExerciseItem) {
        let word = item.text ?? ""
        self.id = item.id
        self.word = word
        self.parts = (item.options ?? []).map { WordPart(chip: $0.label, sound: $0.pronunciation) }
        self.hint = item.hint ?? ""
        self.acceptedAnswers = item.acceptedAnswers ?? [word]
    }

    var soundChips: [String] { parts.map(\.chip) }
}
