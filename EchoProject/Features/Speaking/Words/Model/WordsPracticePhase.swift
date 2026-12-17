// Foundation: Apple's base library of common types and utilities.
import Foundation

// Every state of the Words screen, from listening to the result and the recovery states.
enum WordsPracticePhase: Equatable {

    case preparing

    case listen
    case playing
    case listened

    case readyToRecord
    case recording
    case checking

    case result(WordVerdict)

    case help
    case guidedHelp

    case noVoice
    case notUnderstood
    case recordingFailed
    case micDenied
    case unavailable

    case finished(Outcome)
}
