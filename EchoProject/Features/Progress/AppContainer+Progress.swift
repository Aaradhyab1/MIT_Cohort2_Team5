// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the shared report service the Progress screens read from.
extension AppContainer {
    var progressReports: any ProgressReportService {
        SessionProgressReportService(
            content: content, progress: progress, profile: profile,
            engine: SessionProgressEngine(content: content, progress: progress)
        )
    }
}
