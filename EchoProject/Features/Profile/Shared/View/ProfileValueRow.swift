// SwiftUI: builds this file's views and layout.
import SwiftUI

// Row showing a label and its value.
struct ProfileValueRow: View {
    let label: String
    var value: String? = nil
    var labelColor: Color = EchoColor.textPrimary
    var showsChevron = false

    var body: some View {
        HStack(spacing: EchoSpacing.s) {
            Text(label)
                .echoFont(.body)
                .foregroundStyle(labelColor)
            Spacer(minLength: EchoSpacing.s)
            if let value {
                Text(value)
                    .echoFont(.body)
                    .foregroundStyle(EchoColor.textSecondary)
                    .multilineTextAlignment(.trailing)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .echoFont(.caption, .semibold)
                    .foregroundStyle(EchoColor.textSecondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, EchoSpacing.l)
        .frame(minHeight: 48)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
