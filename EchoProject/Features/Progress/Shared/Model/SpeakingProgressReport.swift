// Foundation: Apple's base library of common types and utilities.
import Foundation

// Everything the Speaking progress screen shows.
struct SpeakingProgressReport: Hashable {
    let subtitle: String
    let level: ProgressLevel
    let newWordsThisWeek: Int
    let dailyWords: [ProgressDayValue]
    let wordExamples: [String]
    let moments: [ProgressSpeechMoment]
    let path: [ProgressPathStep]
    let footnote: String
}
