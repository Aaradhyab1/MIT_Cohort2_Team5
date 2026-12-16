import SwiftUI

/// The current level's other categories as round tiles with progress rings, spread across
/// the row. Today's category is in the hero card, so no tile here is highlighted.
struct CategoryTilesRow: View {
    let groups: [PracticeGroup]
    let onSelect: (PracticeGroup) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(groups) { group in
                EchoCategoryTile(
                    title: group.title,
                    detail: group.detailText,
                    imageName: group.imageName,
                    progress: group.progressFraction,
                    isCurrent: false,
                    artworkOpacity: ListeningHomeStyle.artworkOpacity,
                    action: { onSelect(group) }
                )
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, EchoSpacing.xs)
    }
}

/// Shared look for artwork on Listening home, so every picture on the screen matches.
enum ListeningHomeStyle {
    /// Artwork is softened very slightly so it sits calmly behind the text.
    static let artworkOpacity: Double = 0.9
}
    