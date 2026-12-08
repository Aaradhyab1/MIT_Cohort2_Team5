import SwiftUI

/// A tappable row with a chevron, e.g. "Settings ›".
struct ProfileLinkRow: View {
    let label: String
    var value: String? = nil
    var labelColor: Color = EchoColor.textPrimary
    var showsChevron = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ProfileValueRow(label: label, value: value, labelColor: labelColor, showsChevron: showsChevron)
        }
        .buttonStyle(.plain)
    }
}
