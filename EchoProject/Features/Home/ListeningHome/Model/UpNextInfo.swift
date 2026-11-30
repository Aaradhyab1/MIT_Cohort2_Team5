import Foundation

/// The locked "Up next · Level 4" card at the bottom of Listening home.
/// It stays grey, but can be tapped to look inside the next level.
struct UpNextInfo: Hashable {
    let levelId: String     // "listening.comprehension"
    let eyebrow: String     // "Up next · Level 4"
    let title: String       // "Understand sounds"
    let detail: String      // "Play 4 more games to unlock."
    let imageName: String
}
