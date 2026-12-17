// CoreGraphics: for CGPoint and CGSize.
import CoreGraphics

// The arc the friend travels, as fractions of the drawing area so it scales with the screen.
enum SoundPathCurve {
    static let endX = 0.80

    static func point(at t: Double, in size: CGSize, startX: Double = 0.10) -> CGPoint {
        let x = startX + (endX - startX) * t
        let y = 0.78 - 0.26 * sin(.pi * t * 0.9) + 0.04 * t
        return CGPoint(x: size.width * x, y: size.height * y)
    }
}
