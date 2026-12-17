// SwiftUI: for Color.
import SwiftUI

// App colour tokens for text, accents and surfaces; screens use these instead of literal colours.
enum EchoColor {

    static let textPrimary = Color(hex: 0x0C1E3C)
    static let textSecondary = Color(hex: 0x63748B)
    static let textTertiary = Color(hex: 0x3D4D66)
    static let textOnAccent = Color.white
    static let textLocked = Color(hex: 0x737882)
    static let textLockedStrong = Color(hex: 0x545963)

    static let accent = Color(hex: 0x0A7CFF)
    static let accentFill = Color(hex: 0x0A84FF)

    static let backgroundTop = Color(hex: 0xF3F9FF)
    static let backgroundMiddle = Color(hex: 0xE6F2FD)
    static let backgroundBottom = Color(hex: 0xD2E7F9)
    static let heroSurface = Color(hex: 0xEAF3FE)
    static let cardSurface = Color.white.opacity(0.72)
    static let pillSurface = Color.white.opacity(0.90)
    static let badgeSurface = Color.white.opacity(0.88)
    static let surfaceStroke = Color.white.opacity(0.95)
    static let lockedSurface = Color(hex: 0xEBEDF1)
    static let lockedStroke = Color(hex: 0xEFF2F7)
    static let ringTrack = Color(hex: 0xCCDEF7)

    // Illustration palette, for artwork only, never text or controls.
    enum Paper {
        static let blue = Color(hex: 0x3D7BFF)
        static let lightBlue = Color(hex: 0x8FB4FF)
        static let navy = Color(hex: 0x1B2A4A)
        static let sunshine = Color(hex: 0xFFC857)
        static let coral = Color(hex: 0xFF8E7A)
        static let mint = Color(hex: 0x7BC8A4)
        static let cream = Color(hex: 0xFFF4E4)
        static let sky = Color(hex: 0xEAF3FE)
    }
}

// Creates a colour from a hex value like 0x0A7CFF.
extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
