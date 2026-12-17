// SwiftUI: builds this file's views and layout.
import SwiftUI

// Glass card surface used on the Progress screens.
struct ProgressGlassCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(21)
            .frame(maxWidth: .infinity, alignment: .leading)
            .progressGlassSurface()
    }
}
