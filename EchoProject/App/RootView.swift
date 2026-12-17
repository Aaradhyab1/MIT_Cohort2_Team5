// SwiftUI: builds this file's views and layout.
import SwiftUI

// Top-level screen: onboarding until it is done, then the tab bar; draws shared overlays on top of both.
struct RootView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router

    var body: some View {
        ZStack {
            content

            if let overlay = router.overlay {
                overlayView(overlay)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(.easeOut(duration: 0.2), value: router.overlay)
    }

    @ViewBuilder
    private var content: some View {
        @Bindable var router = router

        if router.isOnboardingComplete {
            MainTabView()
        } else {
            NavigationStack(path: $router.onboardingPath) {
                SplashView(vm: container.makeSplashViewModel())
                    .navigationDestination(for: Route.self) { route in
                        RouteDestinationView(route: route)
                    }
            }
        }
    }

    @ViewBuilder
    private func overlayView(_ overlay: AppRouter.Overlay) -> some View {
        switch overlay {
        case .leavePractice:
            LeavePracticeOverlay(vm: container.makeLeavePracticeViewModel())
        }
    }
}

#Preview("Onboarding") {
    let container = AppContainer.dummy()
    return RootView()
        .environment(container)
        .environment(container.router)
}

#Preview("Past onboarding") {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return RootView()
        .environment(container)
        .environment(container.router)
}
