// Foundation: Apple's base library of common types and utilities.
import Foundation

// The week's streak and days practised.
struct ProgressWeekSummary: Hashable {
    let streakDays: Int
    let sessions: Int
    let days: [ProgressWeekDay]
}
