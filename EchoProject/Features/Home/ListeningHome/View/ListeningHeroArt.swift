// SwiftUI: builds this file's views and layout.
import SwiftUI
// UIKit: UIImage(named:), to check whether an artwork asset exists yet.
import UIKit

// Artwork inside Listening home's Today's practice card.
struct ListeningHeroArt: View {
    let imageName: String?

    var body: some View {
        if let imageName, UIImage(named: imageName) != nil {
            ZStack(alignment: .top) {
                EchoAssetImage(name: "img_grass_mound")
                    .frame(width: 276, height: 140)
                    .offset(y: 35)

                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200, maxHeight: 128, alignment: .bottom)
                    .frame(width: 276, height: 150, alignment: .bottom)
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
        ListeningHeroArt(imageName: nil)
    }
    .padding()
    .echoScreenBackground()
}
