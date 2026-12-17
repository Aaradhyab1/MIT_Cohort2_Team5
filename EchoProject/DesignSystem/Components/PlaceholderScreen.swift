// SwiftUI: builds this file's views and layout.
import SwiftUI

// Simple stand-in screen for features that are not built yet.
struct PlaceholderScreen: View {
    let title: String
    var note: String? = nil

    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .echoFont(.title, .bold)
                .foregroundStyle(EchoColor.textPrimary)
            if let note {
                Text(note)
                    .echoFont(.caption)
                    .foregroundStyle(EchoColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .echoScreenBackground()
        .navigationTitle(title)
    }
}

#Preview {
    NavigationStack {
        PlaceholderScreen(title: "Quick Check", note: "8 questions: Often / Sometimes / Never")
    }
}
