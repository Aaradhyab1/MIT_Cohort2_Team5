import SwiftUI
import UIKit    // UIImage(named:) to check whether the exercise's hero picture exists

/// Listening home's hero picture: the sound sources of the exercise behind
/// "Start exercise" ("hero_identification_animals": a cow and a sheep), standing on the
/// same grass mound as Echo, in the same 276 × 175 pt art box. No frame, no animation.
/// With no image name (Level 3), or no hero picture yet, Echo on his mound is shown instead.
struct ListeningHeroArt: View {
    let imageName: String?

    var body: some View {
        if let imageName, UIImage(named: imageName) != nil {
            ZStack(alignment: .top) {
                // Placed exactly where Echo's own mound sits in "img_echo_art".
                EchoAssetImage(name: "img_grass_mound")
                    .frame(width: 276, height: 140)
                    .offset(y: 35)

                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200, maxHeight: 128, alignment: .bottom)
                    .frame(width: 276, height: 150, alignment: .bottom)   // feet on the mound
                    .accessibilityHidden(true)
            }
            .frame(width: 276, height: 175, alignment: .top)
        } else {
            EchoHeroArt()
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        ListeningHeroArt(imageName: "hero_identification_animals")
        ListeningHeroArt(imageName: nil)   // Echo
    }
    .padding()
    .echoScreenBackground()
}
