// SwiftUI: builds this file's views and layout.
import SwiftUI

// Field showing the chosen level; tapping opens the list.
struct LevelDropdownField: View {
    let selected: LevelGuide?
    let isOpen: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: EchoSpacing.m) {
                if let selected {
                    LevelNumberBadge(number: selected.number)
                    Text(selected.title)
                        .foregroundStyle(EchoColor.textPrimary)
                } else {
                    Text("Choose a level")
                        .foregroundStyle(EchoColor.textSecondary)
                }
                Spacer()
                Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(EchoColor.textSecondary)
            }
            .echoFont(.body)
            .padding(.horizontal, EchoSpacing.l)
            .frame(height: 56)
            .background(EchoColor.overlayControl, in: .rect(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.6), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Starting level")
        .accessibilityValue(selected?.title ?? "None chosen")
        .accessibilityHint(isOpen ? "Hides the levels" : "Shows the levels")
    }
}
