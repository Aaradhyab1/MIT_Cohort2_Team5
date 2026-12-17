// Foundation: Apple's base library of common types and utilities.
import Foundation

// The child's current level in a track and how far through it they are.
struct ProgressLevel: Hashable {
    let name: String
    let detail: String
    let number: Int
    let total: Int
    let completion: Double

    var completedLevels: Int { number - 1 }
}
