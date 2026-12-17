// Foundation: Apple's base library of common types and utilities.
import Foundation

// One answer the child can say, with its picture slot.
struct ConversationChoice: Identifiable, Hashable {
    let id: String
    let label: String
    let imageName: String?
}

// One question in the role-play, built from an ExerciseItem: question text, choices and background.
struct ConversationTurn: Identifiable, Hashable {
    let id: String
    let question: String
    let choices: [ConversationChoice]
    let prompt: String
    let imageName: String?
    let confirmationTemplate: String

    init(_ item: ExerciseItem) {
        id = item.id
        question = item.text ?? ""
        choices = (item.options ?? []).map { option in
            ConversationChoice(id: option.id, label: option.label, imageName: option.image)
        }
        prompt = item.prompt ?? "Tell the shopkeeper what you would like."
        imageName = item.image
        confirmationTemplate = item.hint ?? "{choice}, great choice!"
    }

    // What the shopkeeper says back after a valid answer, e.g. "Chocolate, great choice!".
    func confirmation(for choice: ConversationChoice) -> String {
        confirmationTemplate
            .replacingOccurrences(of: "{choice}", with: choice.label.lowercased())
            .capitalizingFirstLetter()
    }

    var retryLine: String {
        "Sorry, you can only choose \(Self.listed(choices.map { $0.label.lowercased() })). Which one would you like?"
    }

    static func listed(_ words: [String]) -> String {
        guard let last = words.last else { return "" }
        let rest = words.dropLast()
        return rest.isEmpty ? last : rest.joined(separator: ", ") + " or " + last
    }
}

private extension String {
    func capitalizingFirstLetter() -> String {
        prefix(1).uppercased() + dropFirst()
    }
}
