// Foundation: Apple's base library of common types and utilities.
import Foundation

// Everything the Listening progress screen shows.
struct ListeningProgressReport: Hashable {
    let subtitle: String
    let level: ProgressLevel
    let weeklyAccuracy: Double
    let accuracyChange: Double
    let dailyAccuracy: [ProgressDayValue]
    let skills: [ProgressSkill]
    let path: [ProgressPathStep]
    let footnote: String
}
