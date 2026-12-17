// SwiftUI: builds this file's views and layout.
import SwiftUI

// Spacing scale for padding and stack gaps, plus the shared bottom-button inset.
enum EchoSpacing {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 28

    static let screenHorizontal: CGFloat = 20
    static let section: CGFloat = 28
    static let homeSection: CGFloat = 20
    static let bottomAction: CGFloat = 16
    static let buttonStack: CGFloat = 12
}

// Fixed sizes shared by every screen, such as the main button's width and height.
enum EchoSize {
    static let buttonWidth: CGFloat = 280
    static let buttonHeight: CGFloat = 56
}

// Corner radii for cards, thumbnails and the hero card.
enum EchoRadius {
    static let thumbnailSmall: CGFloat = 14
    static let thumbnail: CGFloat = 16
    static let card: CGFloat = 22
    static let cardLarge: CGFloat = 24
    static let hero: CGFloat = 32
}

// Shadow presets; the radii are half Figma's blur values.
struct EchoShadow {
    let color: Color
    let radius: CGFloat
    let y: CGFloat

    static let card = EchoShadow(color: Color(hex: 0x0C3373, opacity: 0.10), radius: 12, y: 8)
    static let hero = EchoShadow(color: Color(hex: 0x0C3373, opacity: 0.12), radius: 14, y: 10)
    static let badge = EchoShadow(color: Color(hex: 0x0C3373, opacity: 0.12), radius: 6, y: 4)
    static let primaryButton = EchoShadow(color: Color(hex: 0x007AFF, opacity: 0.28), radius: 15, y: 10)
    static let none = EchoShadow(color: .clear, radius: 0, y: 0)
}

// Applies one of the shadow presets.
extension View {
    func echoShadow(_ shadow: EchoShadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, x: 0, y: shadow.y)
    }
}
