// SwiftUI: builds this file's views and layout.
import SwiftUI

// Section title with an optional subtitle and trailing action button.
struct EchoSectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: EchoSpacing.xs) {
                Text(title)
                    .echoFont(.subheading, .semibold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .echoFont(.supporting)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .foregroundStyle(EchoColor.textSecondary)
                }
            }
            Spacer(minLength: EchoSpacing.s)
            if let actionTitle, let action {
                Button(action: action) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(EchoColor.accent)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(actionTitle)
                .padding(.trailing, -12)
            }
        }
    }
}
