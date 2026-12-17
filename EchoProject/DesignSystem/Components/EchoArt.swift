// SwiftUI: builds this file's views and layout.
import SwiftUI
// UIKit: UIImage(named:), to check whether an artwork asset exists yet.
import UIKit

// Shows an artwork asset by name, scaled to fit; an empty space if the asset is missing.
struct EchoAssetImage: View {
    let name: String

    var body: some View {
        if UIImage(named: name) != nil {
            Image(name)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(EchoColor.ringTrack, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                .overlay {
                    Text(name)
                        .echoFont(.caption)
                        .foregroundStyle(EchoColor.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(4)
                }
                .accessibilityHidden(true)
        }
    }
}

// A character standing on a soft grass mound.
struct EchoGrassStage<Character: View>: View {
    let size: CGFloat
    var characterScale: CGFloat = 1.064
    var characterTop: CGFloat = -0.029
    var showsFrontGrass = true
    @ViewBuilder let character: () -> Character

    var body: some View {
        ZStack(alignment: .topLeading) {
            EchoAssetImage(name: "img_grass_mound")
                .frame(width: size * 1.769, height: size * 0.897)
                .offset(x: size * -0.385, y: size * 0.192)

            character()
                .frame(width: size * characterScale, height: size * characterScale)
                .offset(x: size * (1 - characterScale) / 2, y: size * characterTop)

            EchoAssetImage(name: "img_grass_strip")
                .frame(width: size * 0.769, height: size * 0.154)
                .offset(x: size * 0.077, y: size * 0.821)
                .opacity(showsFrontGrass ? 1 : 0)
        }
        .frame(width: size, height: size, alignment: .topLeading)
    }
}

// Fades an image's edges into a soft circle.
extension View {
    func echoFeatheredCircle() -> some View {
        mask {
            EllipticalGradient(
                stops: [
                    .init(color: .black, location: 0),
                    .init(color: .black, location: 0.78),
                    .init(color: .clear, location: 1)
                ],
                center: .center,
                startRadiusFraction: 0,
                endRadiusFraction: 0.5
            )
        }
    }
}

#Preview("Grass stage") {
    EchoGrassStage(size: 210) {
        EchoAssetImage(name: "img_echo_hero")
    }
    .padding(100)
    .echoScreenBackground()
}
