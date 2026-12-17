// SwiftUI: builds this file's views and layout.
import SwiftUI

// Horizontal row of category tiles for the current level; tapping a tile opens it.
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

// Colours and sizes used only on Listening home.
enum ListeningHomeStyle {
    static let artworkOpacity: Double = 0.9
}
    