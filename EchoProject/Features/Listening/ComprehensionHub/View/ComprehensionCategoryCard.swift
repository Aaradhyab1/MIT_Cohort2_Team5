import SwiftUI

/// White tile with a picture, the category name and its progress.
/// Every tile looks the same; only built categories (Stories) respond to a tap.
struct ComprehensionCategoryCard: View {
    let category: ComprehensionCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: EchoSpacing.s) {
                EchoAssetImage(name: category.imageName)
                    .echoSoftContrast()
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(.rect(cornerRadius: EchoRadius.card))

                HStack(spacing: EchoSpacing.xs) {
                    Text(category.title)
                        .echoFont(.body, .bold)
                        .foregroundStyle(EchoColor.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .echoFont(.caption, .semibold)
                        .foregroundStyle(EchoColor.textSecondary)
                        .accessibilityHidden(true)
                }

                HStack(spacing: EchoSpacing.s) {
                    ProgressView(value: category.fraction)
                        .tint(EchoColor.accent)
                    Text(category.detailText)
                        .echoFont(.caption)
                        .foregroundStyle(EchoColor.textSecondary)
                        .monospacedDigit()
                }
            }
            .padding(EchoSpacing.m)
            .background(.white, in: .rect(cornerRadius: EchoRadius.cardLarge))
            .echoShadow(.card)
            .contentShape(.rect(cornerRadius: EchoRadius.cardLarge))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(category.title)
        .accessibilityValue(category.detailText)
    }
}
