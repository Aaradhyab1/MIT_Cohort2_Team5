import SwiftUI

/// The gentle "try Level 2" / "ready for Level 4?" card on Listening home.
struct LevelSuggestionCardView: View {
    let card: LevelSuggestionCard
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: EchoSpacing.m) {
            HStack(alignment: .top, spacing: EchoSpacing.m) {
                Image(systemName: isStepDown ? "leaf.fill" : "star.fill")
                    .font(.title3)
                    .foregroundStyle(EchoColor.accent)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: EchoSpacing.xs) {
                    Text(card.title)
                        .echoFont(.supporting, .semibold)
                        .foregroundStyle(EchoColor.textPrimary)
                    Text(card.message)
                        .echoFont(.caption)
                        .foregroundStyle(EchoColor.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: EchoSpacing.s) {
                Button(card.declineTitle, action: onDecline)
                    .buttonStyle(.bordered)
                Button(card.acceptTitle, action: onAccept)
                    .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .controlSize(.regular)
        }
        .padding(EchoSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .echoHeroCard()      // same glassy surface as Today's practice
        .accessibilityElement(children: .contain)
    }

    private var isStepDown: Bool {
        if case .stepDown = card.suggestion { return true }
        return false
    }
}

#Preview {
    LevelSuggestionCardView(
        card: LevelSuggestionCard(suggestion: .stepDown(from: 3, to: 2), childName: "Riya"),
        onAccept: {}, onDecline: {}
    )
    .padding()
    .echoScreenBackground()
}
