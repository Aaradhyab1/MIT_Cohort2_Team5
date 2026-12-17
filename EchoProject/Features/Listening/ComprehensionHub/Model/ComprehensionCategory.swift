// Foundation: Apple's base library of common types and utilities.
import Foundation

// One hub tile; collection is nil for categories that are not built yet, so tapping them does nothing.
struct ComprehensionCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let imageName: String
    let collection: String?
    var completed: Int = 0
    var target: Int = 10

    var isAvailable: Bool { collection != nil }

    var fraction: Double {
        target > 0 ? min(Double(completed) / Double(target), 1) : 0
    }

    var detailText: String { "\(completed) / \(target)" }
}
