// Foundation: Apple's base library of common types and utilities.
import Foundation

// Text for the conversation card on Speaking home.
struct ConversationInfo: Hashable {
    let exerciseId: String
    let title: String
    let detail: String
    let imageName: String
}
