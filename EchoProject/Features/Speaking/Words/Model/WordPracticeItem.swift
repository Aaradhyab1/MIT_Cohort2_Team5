import Foundation

/* The below struct is used when we need to hear pronounciation of a word */

struct WordPart: Equatable /* Equatable lets swift compare  values of 2 different objects of the same type with ==  */{
    
    let chip: String /* the word part shown on screen . Ex: "WA" */
    
    let sound: String? /* how the voice agent actually says the word part aloud . Ex: "WAH" */
}

/* The below structure holds the word and its pronounciation details, built from an ExerciseItem struct in Exercise.swift
 */

struct WordPracticeItem: Identifiable, Equatable /* Identifiable protocol lets a value have a stable ID that SWIFTUI can use to tell apart other values  */{
    
    let id: String /// The property needed to adopt Identifiable protocol
    
    let word: String /// The actual word
    
    let parts: [WordPart] /// how the word is actually broken down. EX: "BA" + "LOON"
    
    let hint: String /// How to say that word. EX: Ba . loon -> Baloon

    let acceptedAnswers: [String] /// what counts as right words . EX: ["baloon","balun"]

    init(_ item: ExerciseItem) {
        let word = item.text ?? ""
        self.id = item.id
        self.word = word
        self.parts = (item.options ?? []).map { WordPart(chip: $0.label, sound: $0.pronunciation) } /* Gets the exercise options, or an empty list if there are none. It turns each option into a WordPart: the option’s label becomes the visible chip, and its pronunciation becomes the sound spoken aloud. */
        self.hint = item.hint ?? ""
        self.acceptedAnswers = item.acceptedAnswers ?? [word]
    }

    var soundChips: [String] { parts.map(\.chip) }     /* For example, if parts contains chips "S" and "UN", then soundChips returns ["S", "UN"]. parts.map(\.chip) means: “go through every part and collect its chip value.” */
}
