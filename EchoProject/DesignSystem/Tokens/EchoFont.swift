// SwiftUI: builds this file's views and layout.
import SwiftUI

// Named text sizes used across the app, mapped to system text styles so Dynamic Type still works.
enum EchoTextStyle {
    case display
    case title
    case heading
    case subheading
    case body
    case supporting
    case caption

    var textStyle: Font.TextStyle {
        switch self {
        case .display: .largeTitle
        case .title: .title
        case .heading: .title2
        case .subheading: .title3
        case .body: .body
        case .supporting: .subheadline
        case .caption: .footnote
        }
    }

    var size: CGFloat {
        switch self {
        case .display: 34
        case .title: 28
        case .heading: 22
        case .subheading: 20
        case .body: 17
        case .supporting: 15
        case .caption: 13
        }
    }

    var tracking: CGFloat { size >= 20 ? -0.005 * size : 0 }
}

// Builds the app font for a text style and weight.
enum EchoFont {
    static func font(_ style: EchoTextStyle, _ weight: Font.Weight = .regular) -> Font {
        .system(style.textStyle, weight: weight)
    }
}

// Shorthand: .echoFont(.title, .bold) on any text.
extension View {
    func echoFont(_ style: EchoTextStyle, _ weight: Font.Weight = .regular) -> some View {
        font(EchoFont.font(style, weight)).tracking(style.tracking)
    }
}
