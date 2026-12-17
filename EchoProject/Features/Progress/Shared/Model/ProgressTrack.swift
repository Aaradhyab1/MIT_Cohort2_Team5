// Foundation: Apple's base library of common types and utilities.
import Foundation

// Listening or Speaking on the Progress tab.
enum ProgressTrack: String, CaseIterable, Identifiable, Hashable {
    case listening
    case speaking

    var id: Self { self }

    var title: String {
        switch self {
        case .listening: "Listening"
        case .speaking: "Speaking"
        }
    }

    var symbol: String {
        switch self {
        case .listening: "ear"
        case .speaking: "mic.fill"
        }
    }
}
