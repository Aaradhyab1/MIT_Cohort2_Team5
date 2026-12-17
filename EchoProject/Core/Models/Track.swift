// Foundation: Apple's base library of common types and utilities.
import Foundation

// Listening or Speaking, the app's two learning tracks.
enum Track: String, Codable, Hashable, CaseIterable {
    case listening
    case speaking
}
