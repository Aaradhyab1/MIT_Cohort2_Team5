// SwiftUI: builds this file's views and layout.
import SwiftUI

// Small capsule with a fact such as "3 min" or "5 sounds".
struct EchoMetaPill: View {
    let text: String
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: EchoSpacing.xs) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            Text(text)
        }
        .echoFont(.caption, .semibold)
        .foregroundStyle(EchoColor.accent)
        .padding(.vertical, 7)
        .padding(.horizontal, EchoSpacing.m)
        .background(EchoColor.pillSurface, in: Capsule())
    }
}

// Floating "Level 2" badge on cards.
struct EchoLevelBadge: View {
    let level: Int
    let text: String

    var body: some View {
        HStack(spacing: EchoSpacing.s) {
            Text(level, format: .number)
                .echoFont(.caption, .semibold)
                .foregroundStyle(EchoColor.textOnAccent)
                .frame(width: 24, height: 24)
                .background(EchoColor.accent, in: Circle())
                .accessibilityHidden(true)
            Text(text)
                .echoFont(.supporting, .semibold)
                .foregroundStyle(EchoColor.textPrimary)
        }
        .padding(.vertical, 6)
        .padding(.leading, 6)
        .padding(.trailing, EchoSpacing.m)
        .background(EchoColor.badgeSurface, in: Capsule())
        .overlay(Capsule().stroke(.white, lineWidth: 1))
        .echoShadow(.badge)
    }
}
