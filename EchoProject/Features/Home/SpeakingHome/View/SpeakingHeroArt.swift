import SwiftUI
import UIKit    // UIImage(named:) to check whether the exercise's hero picture exists

/// Speaking home's hero picture: Leo or Mia doing the exercise behind "Start exercise"
/// ("hero_words_one_syllable": Mia with a sun card).
///
/// The picture is shown as it is: no grass mound (these are half-length portraits, not
/// characters standing on the ground) and no animation. If the exercise has no hero
/// picture yet, the original Leo on his grass mound is shown instead.
struct SpeakingHeroArt: View {
    let imageName: String

    var body: some View {
        if UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 276, height: 175)   // same art box as Listening home's hero
                .accessibilityHidden(true)
        } else {
            LeoSpeakingArt()
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        SpeakingHeroArt(imageName: "hero_words_one_syllable")
        SpeakingHeroArt(imageName: "hero_missing")   // falls back to Leo
    }
    .padding()
    .echoScreenBackground()
}
