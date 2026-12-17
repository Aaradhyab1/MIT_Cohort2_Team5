// Foundation: Apple's base library of common types and utilities.
import Foundation

// Every state of the Conversation screen; the View draws one layout per phase.
enum ConversationPhase: Equatable {
    case intro
    case preparing
    case shopkeeperTalking
    case yourTurn
    case recording
    case checking
    case finished
    case micDenied
    case unavailable
}
