import SwiftUI

/// The card used for charts and lists. Same translucent `echoCard()` surface as the
/// Listening and Speaking home tiles, so every tab looks alike.
struct ProgressPlainCard<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .progressGlassSurface()
    }
}

extension View {
    /// Same surface as the Listening hero card (`echoHeroCard()`): heroSurface fill,
    /// white hairline and hero shadow, at the normal card corner radius.
    func progressGlassSurface(cornerRadius: CGFloat = EchoRadius.card) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(EchoColor.heroSurface, in: shape)
            .overlay(shape.stroke(EchoColor.surfaceStroke, lineWidth: 1))
            .echoShadow(.hero)
    }
}
