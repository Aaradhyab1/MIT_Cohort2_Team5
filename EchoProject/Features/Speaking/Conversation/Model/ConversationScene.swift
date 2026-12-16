import Foundation

/// Everything that makes one conversation look and sound like its own place: who Mia is
/// playing, the pictures behind the chat, and what she says at the end.
/// The chat itself (questions, choices, checking) is the same for every conversation.
struct ConversationScene: Hashable {
    /// Who the child talks to, used in "Listen to the shopkeeper…".
    let partner: String
    /// Name over the speech bubble, e.g. "SHOPKEEPER".
    let speakerLabel: String
    /// Full-screen picture while the conversation is starting.
    let introBackground: String
    /// Picture used when a turn has no picture of its own.
    let turnBackground: String
    /// Empty version of the place, for the end screen.
    let endBackground: String
    /// Big line on the end screen and the start of what Mia says last.
    let endTitle: String
    /// Smaller line under it.
    let endLine: String
    /// The ice cream shop builds a picture of the order on the counter; others show none.
    let showsOrderPicture: Bool

    /// What Mia says after the last answer.
    var spokenEnding: String { "\(endTitle) \(endLine)" }

    static let iceCreamShop = ConversationScene(
        partner: "the shopkeeper",
        speakerLabel: "SHOPKEEPER",
        introBackground: "img_bg_conversation_intro",
        turnBackground: "img_bg_conversation_flavour",
        endBackground: "img_bg_conversation_plain",
        endTitle: "Here you go!",
        endLine: "Your ice cream is ready.",
        showsOrderPicture: true
    )

    static let doctorVisit = ConversationScene(
        partner: "the doctor",
        speakerLabel: "DOCTOR MIA",
        introBackground: "img_bg_conversation_doctor",
        turnBackground: "img_bg_conversation_doctor",
        endBackground: "img_bg_conversation_doctor_plain",
        endTitle: "All done!",
        endLine: "You were so brave at the doctor.",
        showsOrderPicture: false
    )

    static let newFriend = ConversationScene(
        partner: "your new friend",
        speakerLabel: "MIA",
        introBackground: "img_bg_conversation_park",
        turnBackground: "img_bg_conversation_park",
        endBackground: "img_bg_conversation_park_plain",
        endTitle: "Let's play!",
        endLine: "You made a new friend today.",
        showsOrderPicture: false
    )

    /// The scene for one conversation exercise; the ice cream shop when the id is unknown.
    static func forExercise(_ exerciseId: String) -> ConversationScene {
        switch exerciseId {
        case "conversation.doctor-visit": doctorVisit
        case "conversation.new-friend": newFriend
        default: iceCreamShop
        }
    }
}
