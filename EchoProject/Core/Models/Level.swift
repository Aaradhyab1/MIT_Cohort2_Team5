// Foundation: Apple's base library of common types and utilities.
import Foundation

// One level of a track, listing its exercises in order.
struct Level: Codable, Identifiable, Hashable {
    let id: String
    let track: Track
    let order: Int
    let title: String
    let subtitle: String
    let illustration: String
    let exerciseIds: [String]
}
