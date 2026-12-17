// SwiftUI: builds this file's views and layout.
import SwiftUI

// Colours and the secondary button style used on practice screens.
extension EchoColor {
    static let pillSurfaceTinted = Color(hex: 0x0A7CFF, opacity: 0.10)

    static let tipSurface = Color(hex: 0xFFC757, opacity: 0.22)
    static let tipLabel = Color(hex: 0x7A5200)

    static let scrim = Color(hex: 0x0D1F3D, opacity: 0.22)
    static let alertSurface = Color.white.opacity(0.86)
    static let danger = Color(hex: 0xFF3B30)
    static let dangerSurface = Color(hex: 0xFFF1F2)
}

extension EchoShadow {
    static let alert = EchoShadow(color: Color(hex: 0x142337, opacity: 0.24), radius: 35, y: 24)
}

// Secondary action style: outlined capsule, same size as the primary button.
struct EchoSecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .echoFont(.body, .medium)
            .foregroundStyle(EchoColor.textPrimary)
            .frame(maxWidth: EchoSize.buttonWidth, minHeight: EchoSize.buttonHeight)
            .glassEffect(.regular.interactive(), in: .capsule)
            .opacity(isEnabled ? 1 : 0.5)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == EchoSecondaryButtonStyle {
    static var echoSecondary: EchoSecondaryButtonStyle { .init() }
}
