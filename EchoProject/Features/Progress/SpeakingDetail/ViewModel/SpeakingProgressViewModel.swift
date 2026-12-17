// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Loads the Speaking report, with loading, error and retry states.
@Observable
@MainActor
final class SpeakingProgressViewModel {
    private(set) var state: ProgressLoadState<SpeakingProgressReport> = .loading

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

    var bestDayId: Int? {
        state.value?.dailyWords.filter { $0.value != nil }.max { ($0.value ?? 0) < ($1.value ?? 0) }?.id
    }

    func load() async {
        if state.value != nil { return }
        await fetch()
    }

    func didTapRetry() async {
        state = .loading
        await fetch()
    }

    private func fetch() async {
        do {
            state = .loaded(try await service.speaking())
        } catch {
            state = .failed("We couldn’t load speaking progress right now.")
        }
    }
}
