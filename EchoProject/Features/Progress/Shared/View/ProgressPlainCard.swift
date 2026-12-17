// SwiftUI: builds this file's views and layout.
import SwiftUI

// Plain white card surface used on the Progress screens.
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
    func progressGlassSurface(cornerRadius: CGFloat = EchoRadius.card) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(EchoColor.heroSurface, in: shape)
            .overlay(shape.stroke(EchoColor.surfaceStroke, lineWidth: 1))
            .echoShadow(.hero)
    }
}
