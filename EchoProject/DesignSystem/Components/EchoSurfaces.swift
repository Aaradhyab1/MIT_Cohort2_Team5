// SwiftUI: builds this file's views and layout.
import SwiftUI

// Card surfaces: the standard translucent card and the larger hero card.
extension View {
    func echoCard(cornerRadius: CGFloat = EchoRadius.card) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(EchoColor.cardSurface, in: shape)
            .overlay(shape.stroke(EchoColor.surfaceStroke, lineWidth: 1))
            .echoShadow(.card)
    }

    func echoHeroCard() -> some View {
        let shape = RoundedRectangle(cornerRadius: EchoRadius.hero, style: .continuous)
        return background(EchoColor.heroSurface, in: shape)
            .overlay(shape.stroke(EchoColor.surfaceStroke, lineWidth: 1))
            .echoShadow(.hero)
    }
}
