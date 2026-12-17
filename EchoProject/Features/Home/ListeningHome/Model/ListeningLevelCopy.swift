// Foundation: Apple's base library of common types and utilities.
import Foundation

// Titles and one-line descriptions for each Listening level.
enum ListeningLevelCopy {
    static func title(forLevel number: Int) -> String {
        switch number {
        case 1: "Notice sounds"
        case 2: "Tell sounds apart"
        case 3: "Identify more sounds"
        case 4: "Understand sounds"
        default: "Keep listening"
        }
    }

    static func subtitle(forLevel number: Int) -> String {
        switch number {
        case 1: "Pick a game, then listen for the sound."
        case 2: "Spot the sound that's different."
        case 3: "Pick a category."
        case 4: "Pick a category."
        default: ""
        }
    }
}
