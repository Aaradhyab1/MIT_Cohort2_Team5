// SwiftUI: for Color.
import SwiftUI

// Extra colours and shadows used only by the onboarding screens.
extension EchoColor {
    static let fieldPlaceholder = Color(hex: 0x8A97A8)
    static let fieldUnderline = Color(hex: 0xD6E3F2)
}

extension EchoColor {
    static let levelBadge = Color(hex: 0xE6F1FF)
    static let exampleSurface = Color(hex: 0xE6F1FF, opacity: 0.8)
    static let overlaySheet = Color(hex: 0xF6FAFF, opacity: 0.92)
    static let overlayControl = Color.white.opacity(0.6)
    static let dropdownSurface = Color.white.opacity(0.7)
    static let overviewSurface = Color.white.opacity(0.5)
    static let infoCardSurface = Color.white.opacity(0.78)
    static let gridDivider = Color(hex: 0x0C1E3C, opacity: 0.08)
}

extension EchoShadow {
    static let overlaySheet = EchoShadow(color: Color(hex: 0x0C3373, opacity: 0.16), radius: 16, y: 12)
    static let dropdown = EchoShadow(color: Color(hex: 0x0D1F3D, opacity: 0.12), radius: 8, y: 10)
}

extension EchoColor {
    static let progressDot = Color(hex: 0xCFE2F7)
    static let stepReached = Color(hex: 0xBFE2FF)
    static let stepReachedText = Color(hex: 0x0088FF)
    static let stepPending = Color(hex: 0xF2F7FD)
    static let stepPendingText = Color(hex: 0x778AA8)
    static let stepDone = Color(hex: 0xE0F7E8)
    static let stepDoneText = Color(hex: 0x14A661)
    static let stepTrack = Color(hex: 0xDFE6EF)
    static let innerSurface = Color.white.opacity(0.66)
    static let symbolTile = Color(hex: 0x0A7CFF, opacity: 0.12)
}

extension EchoShadow {
    static let option = EchoShadow(color: Color(hex: 0x0C3373, opacity: 0.08), radius: 4, y: 2)
}

extension EchoColor {
    static let sheetSurface = Color(hex: 0xF8FBFF)
    static let sheetDivider = Color(hex: 0xDBE5F2)
}
