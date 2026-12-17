// Foundation: for Date.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Handles both paths: Quick Check, or choosing a level, which is saved before onboarding ends.
@Observable
@MainActor
final class ChoosePathViewModel {
    enum Overlay: Equatable {
        case customLevel
        case levelInfo
    }

    let levels: [LevelGuide]

    private(set) var overlay: Overlay?
    private(set) var isLevelListOpen = false
    private(set) var selectedLevel: LevelGuide?

    private let router: AppRouter
    private let profile: any ProfileRepository

    init(router: AppRouter, content: any ContentRepository, profile: any ProfileRepository) {
        self.router = router
        self.profile = profile
        levels = content.levels(for: .listening).map(LevelGuide.init)
    }

    var canContinue: Bool {
        selectedLevel != nil && !isLevelListOpen
    }

    func didTapBack() {
        router.back()
    }

    func didTapQuickCheck() {
        router.go(.quickCheck)
    }

    func didTapChooseLevel() {
        selectedLevel = nil
        isLevelListOpen = false
        overlay = .customLevel
    }

    func didTapLevelInfo() {
        overlay = .levelInfo
    }

    func didDismissOverlay() {
        overlay = nil
        isLevelListOpen = false
    }

    func didTapLevelField() {
        isLevelListOpen.toggle()
    }

    func didSelectLevel(_ level: LevelGuide) {
        selectedLevel = level
        isLevelListOpen = false
    }

    // Saves the chosen level to the profile and finishes onboarding, which shows the tabs.
    func didTapContinue() {
        guard let selectedLevel else { return }
        var child = profile.currentProfile() ?? ChildProfile()
        child.recommendedLevel = selectedLevel.number
        child.levelStartedAt = Date()
        child.onboardingCompleted = true
        profile.save(child)
        overlay = nil
        router.finishOnboarding()
    }
}
