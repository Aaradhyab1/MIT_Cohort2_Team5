// Foundation: Apple's base library of common types and utilities.
import Foundation

// What makes one conversation its own place: who Mia plays, the backgrounds and the ending lines.
struct ConversationScene: Hashable {
    let partner: String
    let speakerLabel: String
    let introBackground: String
    let turnBackground: String
    let endBackground: String
    let endTitle: String
    let endLine: String
    let showsOrderPicture: Bool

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

    // Picks the scene for an exercise id, falling back to the ice cream shop.
    static func forExercise(_ exerciseId: String) -> ConversationScene {
        switch exerciseId {
        case "conversation.doctor-visit": doctorVisit
        case "conversation.new-friend": newFriend
        default: iceCreamShop
        }
    }
}
