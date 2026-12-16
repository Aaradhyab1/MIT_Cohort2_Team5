import SwiftUI

/// A small grey heading ("ABOUT AARAV"), a white rounded card of rows, and an optional
/// grey note under it. Figma: 15 · Profile & Settings, "Echo v2 / Settings row".
struct ProfileSection<Rows: View>: View {
    var title: String? = nil
    var footer: String? = nil
    @ViewBuilder let rows: Rows

    var body: some View {
        VStack(alignment: .leading, spacing: EchoSpacing.s) {
            if let title {
                Text(title.uppercased())
                    .echoFont(.caption, .semibold)
                    .foregroundStyle(EchoColor.textSecondary)
                    .padding(.leading, EchoSpacing.l)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 0) {
                Group(subviews: rows) { subviews in
                    ForEach(subviews.indices, id: \.self) { index in
                        subviews[index]
                        if index < subviews.count - 1 {
                            Divider().padding(.leading, EchoSpacing.l)
                        }
                    }
                }
            }
            .echoCard(cornerRadius: EchoRadius.card)
            if let footer {
                Text(footer)
                    .echoFont(.caption)
                    .foregroundStyle(EchoColor.textSecondary)
                    .padding(.horizontal, EchoSpacing.l)
            }
        }
    }
}
