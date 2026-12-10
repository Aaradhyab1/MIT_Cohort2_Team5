import SwiftUI
import UIKit    // UIImage(named:) to check whether the exercise's hero picture exists

/// Speaking home's hero picture: Leo or Mia doing the exercise behind "Start exercise"
/// ("hero_words_one_syllable": Mia with a sun card), standing behind the grass mound.
///
/// The child gently bobs, as if talking. If the exercise has no hero picture yet, the
/// original Leo calling out (with his animated sound waves) is shown instead.
struct SpeakingHeroArt: View {
    let imageName: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if UIImage(named: imageName) != nil {
            EchoGrassStage(size: 156, characterScale: 0.96, characterTop: 0.006) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .phaseAnimator([false, true]) { art, isUp in
                        art
                            .scaleEffect(isUp && !reduceMotion ? 1.02 : 1, anchor: .bottom)
                            .offset(y: isUp && !reduceMotion ? -2 : 0)
                    } animation: { _ in
                        .easeInOut(duration: 0.9)
                    }
                    .accessibilityHidden(true)
            }
            .id(imageName)   // restart cleanly when the next exercise comes up
            .transition(.opacity)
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
