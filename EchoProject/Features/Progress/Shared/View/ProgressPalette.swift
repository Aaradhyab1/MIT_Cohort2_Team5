import SwiftUI

/// Colours for the Progress tab, taken from the app-wide tokens (`EchoColor`) and the
/// Echo Paper illustration palette, so Progress matches the Listening and Speaking tabs.
enum ProgressPalette {
    static let textPrimary = EchoColor.textPrimary
    static let textSecondary = EchoColor.textSecondary
    /// Listening: the same blue as the rest of the app.
    static let blue = EchoColor.accent
    static let blueSoft = EchoColor.heroSurface
    /// Speaking: a softer mint-green from the illustration palette.
    static let green = Color(hex: 0x3FA77E)
    static let greenText = Color(hex: 0x2B7F5E)
    static let greenSoft = Color(hex: 0xE3F4EC)
    /// Gentle periwinkle instead of a strong purple.
    static let purple = Color(hex: 0x5B7BE0)
    static let purpleSoft = Color(hex: 0xE8EDFC)
    /// Warm honey (Echo Paper "sunshine" family) instead of a bright orange.
    static let orange = Color(hex: 0xE0A93A)
    static let orangeSoft = EchoColor.Paper.cream
    static let track = EchoColor.ringTrack
    static let hairline = rgb(0xEDEFF4)
    static let divider = rgb(0xE6E8EE)
    static let streakFill = EchoColor.Paper.cream
    static let streakText = Color(hex: 0x9A6A14)
    static let dayUpcoming = rgb(0x1F1F21, 0.06)
    static let connectorIdle = rgb(0xDCE1EA)
    static let markerIdle = rgb(0xEEF0F5)
    static let card = Color.white
    static let cardShadow = rgb(0x1A3380, 0.08)
    static let glassShadow = rgb(0x1A4099, 0.10)
    static let glassStroke = Color.white.opacity(0.85)

    static let background = LinearGradient(
        colors: [EchoColor.backgroundTop, EchoColor.backgroundMiddle, EchoColor.backgroundBottom],
        startPoint: .top,
        endPoint: .bottom
    )

    // MARK: - Per track

    static func tint(_ track: ProgressTrack) -> Color {
        track == .listening ? blue : green
    }

    /// Text on a tinted chip or caption needs a darker green to stay readable.
    static func tintText(_ track: ProgressTrack) -> Color {
        track == .listening ? blue : greenText
    }

    static func iconGradient(_ track: ProgressTrack) -> LinearGradient {
        let colors = track == .listening
            ? [Color(hex: 0x5C9DFF), EchoColor.accent]
            : [EchoColor.Paper.mint, Color(hex: 0x3FA77E)]
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    // MARK: - Accents

    static func accent(_ accent: ProgressAccent) -> Color {
        switch accent {
        case .blue: blue
        case .green: green
        case .purple: purple
        case .orange: orange
        }
    }

    static func accentSoft(_ accent: ProgressAccent) -> Color {
        switch accent {
        case .blue: blueSoft
        case .green: greenSoft
        case .purple: purpleSoft
        case .orange: orangeSoft
        }
    }

    private static func rgb(_ hex: UInt32, _ opacity: Double = 1) -> Color {
        Color(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
