// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the summaries shown on the Progress tab.
protocol ProgressReportService {
    func overview() async throws -> ProgressOverviewReport
    func listening() async throws -> ListeningProgressReport
    func speaking() async throws -> SpeakingProgressReport
}

// Returned when a report can't be built.
enum ProgressReportError: Error {
    case unavailable
}
