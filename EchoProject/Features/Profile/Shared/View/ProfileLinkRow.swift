// SwiftUI: builds this file's views and layout.
import SwiftUI

// Tappable row that opens another screen.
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
