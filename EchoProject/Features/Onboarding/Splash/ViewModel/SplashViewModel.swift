// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Plays the logo animation (just the logo with Reduce Motion), then opens the child profile; a tap skips ahead.
@Observable
@MainActor
final class SplashViewModel {
    enum Phase: Equatable {
        case entrance
        case reveal
        case lockup
        case handOff
        case done
    }

    private(set) var phase: Phase = .entrance

    private let router: AppRouter
    private var hasHandedOff = false

    init(router: AppRouter) {
        self.router = router
    }

    func didAppear(reduceMotion: Bool) async {
        guard phase == .entrance else { return }

        do {
            if reduceMotion {
                phase = .lockup
                try await Task.sleep(for: .seconds(1.5))
            } else {
                try await Task.sleep(for: .seconds(0.15))
                phase = .reveal
                try await Task.sleep(for: .seconds(0.85))
                phase = .lockup
                try await Task.sleep(for: .seconds(1.85))
            }

            guard phase == .lockup else { return }
            phase = .handOff
            try await Task.sleep(for: .seconds(0.35))

            guard phase == .handOff else { return }
            phase = .done
        } catch {
        }
    }

    func didTapScreen() {
        phase = .done
    }

    func finishHandOff() {
        guard !hasHandedOff else { return }
        hasHandedOff = true
        router.go(.childProfile)
    }
}
