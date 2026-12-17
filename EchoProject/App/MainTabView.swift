// SwiftUI: builds this file's views and layout.
import SwiftUI

// The Listening, Speaking and Progress tabs, each with its own navigation stack so switching tabs keeps your place.
struct MainTabView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.selectedTab) {
            Tab("Listening", systemImage: "ear.fill", value: AppTab.listening) {
                NavigationStack(path: $router.listeningPath) {
                    ListeningHomeView(vm: container.makeListeningHomeViewModel())
                        .withRouteDestinations()
                }
            }

            Tab("Speaking", systemImage: "microphone.fill", value: AppTab.speaking) {
                NavigationStack(path: $router.speakingPath) {
                    SpeakingHomeView(vm: container.makeSpeakingHomeViewModel())
                        .withRouteDestinations()
                }
            }

            Tab("Progress", systemImage: "chart.bar.xaxis.ascending", value: AppTab.progress) {
                NavigationStack(path: $router.progressPath) {
                    ProgressOverviewView(vm: container.makeProgressOverviewViewModel())
                        .withRouteDestinations()
                }
            }
        }
    }
}

private extension View {
    // Every stack resolves pushed routes through RouteDestinationView.
    func withRouteDestinations() -> some View {
        navigationDestination(for: Route.self) { route in
            RouteDestinationView(route: route)
        }
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return MainTabView()
        .environment(container)
        .environment(container.router)
}
