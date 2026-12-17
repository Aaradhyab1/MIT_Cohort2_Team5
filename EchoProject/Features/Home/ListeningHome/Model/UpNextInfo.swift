// Foundation: Apple's base library of common types and utilities.
import Foundation

// The "Up next" card: the next level and how to open it.
struct UpNextInfo: Hashable {
    let levelId: String
    let eyebrow: String
    let title: String
    let detail: String
    let imageName: String
}
