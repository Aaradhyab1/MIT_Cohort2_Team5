// Foundation: Apple's base library of common types and utilities.
import Foundation

// Every state of the Sentences screen, including recovery states and the completed result.
enum SentencesPracticePhase: Equatable {
    case idle
    case reading
    case paused

    case noSpeech
    case interrupted
    case recognitionFailed
    case micFailed(ReadAloudFailure)
    case micDenied

    case completed(SentencesResult)
}
