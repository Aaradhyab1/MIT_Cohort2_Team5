// Foundation: Apple's base library of common types and utilities.
import Foundation

// Everything the Progress overview shows.
struct ProgressOverviewReport: Hashable {
    let week: ProgressWeekSummary
    let paths: [ProgressPathSummary]
}
