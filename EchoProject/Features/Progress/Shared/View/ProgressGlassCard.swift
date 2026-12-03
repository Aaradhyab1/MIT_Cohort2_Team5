import SwiftUI

/// The card at the top of each Progress screen. Uses the same `echoCard()` surface as
/// the Listening and Speaking home tiles, so every tab looks alike.
struct ProgressGlassCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(21)
            .frame(maxWidth: .infinity, alignment: .leading)
            .progressGlassSurface()
    }
}
