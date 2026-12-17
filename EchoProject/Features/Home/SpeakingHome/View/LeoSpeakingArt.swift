// SwiftUI: builds this file's views and layout.
import SwiftUI

// Leo artwork for the Speaking hero card.
struct LeoSpeakingArt: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        EchoGrassStage(size: 156, characterScale: 0.96, characterTop: 0.006) {
            EchoAssetImage(name: "img_leo_speaking")
                .blendMode(.multiply)
        }
        .overlay(alignment: .topLeading) {
            Image(systemName: "wave.3.right")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(EchoColor.accent)
                .symbolEffect(.variableColor.iterative.reversing, options: .repeating, isActive: !reduceMotion)
                .offset(x: 106, y: 40)
                .accessibilityHidden(true)
        }
    }
}
