// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Keep practising just closes the overlay; Leave stops sounds and returns to where the exercise was started.
@Observable
@MainActor
final class LeavePracticeViewModel {
    private let audio: any AudioPlaybackService
    private let router: AppRouter

    init(audio: any AudioPlaybackService, router: AppRouter) {
        self.audio = audio
        self.router = router
    }

    func keepPractising() {
        router.dismissOverlay()
    }

    func leave() {
        audio.stop()
        router.leavePractice()
    }
}
