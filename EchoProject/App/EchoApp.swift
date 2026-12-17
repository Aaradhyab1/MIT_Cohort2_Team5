// SwiftUI: the App entry point and its window.
import SwiftUI

// App entry point: creates the one AppContainer (dummy data, live mic and voice) and shares it and the router with every screen.
@main
struct EchoApp: App {
    @State private var container = AppContainer.dummy(startPastOnboarding: false, liveSpeech: true, demo: .aarav)

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
                .environment(container.router)
        }
    }
}
