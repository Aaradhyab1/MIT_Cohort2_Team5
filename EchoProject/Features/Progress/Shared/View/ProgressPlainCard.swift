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
            .echoCard()
    }
}
