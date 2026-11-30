import Foundation

/// One tile on the Level 4 "Sound Comprehension" screen, e.g. Stories.
struct ComprehensionCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let imageName: String
    /// The exercise collection it opens ("Stories"). Nil while the category isn't built yet.
    let collection: String?
    var completed: Int = 0
    /// Categories that aren't built yet still show "0 / 10", so all tiles look alike.
    var target: Int = 10

    var isAvailable: Bool { collection != nil }

    /// 0...1 for the progress bar.
    var fraction: Double {
        target > 0 ? min(Double(completed) / Double(target), 1) : 0
    }

    /// "0 / 10"
    var detailText: String { "\(completed) / \(target)" }
}
