// SwiftUI: NavigationPath, the stack of pushed screens for each tab.
import SwiftUI
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// The three tabs at the bottom of the app.
enum AppTab: Hashable {
    case listening
    case speaking
    case progress
}

// Single source of truth for navigation: ViewModels call go, back or popToRoot, and the paths drive each NavigationStack.
@Observable
@MainActor
final class AppRouter {
    enum Overlay: String, Identifiable {
        case leavePractice
        var id: String { rawValue }
    }

    var isOnboardingComplete: Bool
    var selectedTab: AppTab = .listening
    var overlay: Overlay?

    var onboardingPath = NavigationPath()
    var listeningPath = NavigationPath()
    var speakingPath = NavigationPath()
    var progressPath = NavigationPath()

    init(isOnboardingComplete: Bool = false) {
        self.isOnboardingComplete = isOnboardingComplete
    }

    // Pushes onto onboarding until it is finished, then onto the current tab's stack.
    func go(_ route: Route) {
        updateCurrentPath { $0.append(route) }
    }

    func back() {
        updateCurrentPath { path in
            if !path.isEmpty { path.removeLast() }
        }
    }

    func popToRoot() {
        updateCurrentPath { $0 = NavigationPath() }
    }

    func select(_ tab: AppTab) {
        selectedTab = tab
    }

    // Ends onboarding: RootView swaps the onboarding stack for the tab bar.
    func finishOnboarding() {
        onboardingPath = NavigationPath()
        selectedTab = .listening
        isOnboardingComplete = true
    }

    // Overlays drawn by RootView above everything, e.g. "Leave this practice?".
    func presentLeavePractice() {
        overlay = .leavePractice
    }

    func dismissOverlay() {
        overlay = nil
    }

    // Leave on the overlay: removes the exercise and its intro screen, back to where it was started.
    func leavePractice() {
        overlay = nil
        updateCurrentPath { path in
            path.removeLast(min(2, path.count))
        }
    }

    private func updateCurrentPath(_ change: (inout NavigationPath) -> Void) {
        guard isOnboardingComplete else {
            change(&onboardingPath)
            return
        }
        switch selectedTab {
        case .listening: change(&listeningPath)
        case .speaking: change(&speakingPath)
        case .progress: change(&progressPath)
        }
    }
}
