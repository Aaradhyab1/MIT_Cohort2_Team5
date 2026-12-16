import SwiftUI

/// Hero for "Listen for the Animal": the puppy popping up from behind the bush, built from
/// the exercise's own pictures ("img_dog_happy", "img_hide_bush") so it matches the game.
/// Same 276 × 175 pt art box and grass mound as the other Listening heroes.
struct PuppyBushHeroArt: View {
    var body: some View {
        ZStack(alignment: .top) {
            EchoAssetImage(name: "img_grass_mound")
                .frame(width: 276, height: 140)
                .offset(y: 35)

            // The puppy sits behind the bush, its paws hidden, as in the game's reveal.
            Image("img_dog_happy")
                .resizable()
                .scaledToFit()
                .frame(width: 122, height: 98)
                .offset(y: 7)

            Image("img_hide_bush")
                .resizable()
                .scaledToFit()
                .frame(width: 158, height: 95)
                .offset(y: 55)
        }
        .frame(width: 276, height: 175, alignment: .top)
        .accessibilityHidden(true)
    }
}

#Preview {
    PuppyBushHeroArt()
        .padding()
        .echoScreenBackground()
}
