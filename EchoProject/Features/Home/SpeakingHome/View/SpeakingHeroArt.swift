// SwiftUI: builds this file's views and layout.
import SwiftUI
// UIKit: UIImage(named:), to check whether an artwork asset exists yet.
import UIKit

// Artwork inside Speaking home's Today's practice card.
struct SpeakingHeroArt: View {
    let imageName: String?

    var body: some View {
        if let imageName, UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 276, height: 175)
                .accessibilityHidden(true)
        } else {
            LeoSpeakingArt()
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        SpeakingHeroArt(imageName: "hero_words_one_syllable")
        SpeakingHeroArt(imageName: nil)
    }
    .padding()
    .echoScreenBackground()
}
