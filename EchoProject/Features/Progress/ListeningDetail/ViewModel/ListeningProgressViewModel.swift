// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Loads the Listening report, with loading, error and retry states.
@Observable
@MainActor
final class ListeningProgressViewModel {
    private(set) var state: ProgressLoadState<ListeningProgressReport> = .loading

    private let service: any ProgressReportService
    private let router: AppRouter

    init(service: any ProgressReportService, router: AppRouter) {
        self.service = service
        self.router = router
    }

    var chipText: String {
        guard let level = state.value?.level else { return "" }
        return "Level \(level.number) of \(level.total)"
    }

    var latestDayId: Int? {
        state.value?.dailyAccuracy.last { $0.value != nil }?.id
    }

    var accuracyIsUp: Bool {
        (state.value?.accuracyChange ?? 0) >= 0
    }

    func load() async {
        await fetch()
    }

    func didTapRetry() async {
        state = .loading
        await fetch()
    }

    private func fetch() async {
        do {
            state = .loaded(try await service.listening())
        } catch {
            state = .failed("We couldn’t load listening progress right now.")
        }
    }
}
