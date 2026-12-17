// Foundation: Apple's base library of common types and utilities.
import Foundation

// The recommended level with its icon and explanation.
struct LevelRecommendation: Hashable {
    let number: Int
    let heading: String
    let blurb: String
    let symbol: String

    init(level: Level) {
        number = level.order
        heading = "Level \(level.order) \u{00B7} \(level.title)"
        let copy = Self.copy[level.order] ?? (level.subtitle, "star.fill")
        blurb = copy.blurb
        symbol = copy.symbol
    }

    private static let copy: [Int: (blurb: String, symbol: String)] = [
        1: ("Notice when sounds start and stop.", "ear"),
        2: ("Tell different sounds apart.", "waveform.path"),
        3: ("Identify everyday sounds, animals and voices.", "magnifyingglass"),
        4: ("Understand stories, questions and directions.", "brain")
    ]
}
