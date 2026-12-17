// SwiftUI: builds this file's views and layout.
import SwiftUI

// The illustrated full-screen backgrounds used behind exercises.
enum EchoBackdrop {
    case landscape
    case iceCreamShop

    var imageName: String {
        switch self {
        case .landscape: "img_bg_landscape"
        case .iceCreamShop: "img_bg_ice_cream_shop"
        }
    }
}

// Screen backgrounds: the soft blue gradient for normal screens, the illustration for exercises.
extension View {
    func echoScreenBackground() -> some View {
        background { EchoGradientBackground().ignoresSafeArea() }
    }

    func echoExerciseBackground(_ backdrop: EchoBackdrop = .landscape) -> some View {
        background {
            EchoGradientBackground()
                .overlay {
                    Image(backdrop.imageName)
                        .resizable()
                        .scaledToFill()
                        .accessibilityHidden(true)
                }
                .clipped()
                .ignoresSafeArea()
        }
    }
}

// Top-to-bottom gradient of the three background colours.
private struct EchoGradientBackground: View {
    var body: some View {
        LinearGradient(
            colors: [EchoColor.backgroundTop, EchoColor.backgroundMiddle, EchoColor.backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
