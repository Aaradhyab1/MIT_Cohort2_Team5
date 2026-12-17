// Foundation: Apple's base library of common types and utilities.
import Foundation

// The exercise suggested for today and its card text.
struct TodaysPractice: Hashable {
    let exerciseId: String
    let badgeNumber: Int
    let badgeText: String
    let title: String
    let summary: String
    let minutesText: String
    let countText: String

    var heroImageName: String {
        "hero_" + exerciseId
            .replacingOccurrences(of: ".", with: "_")
            .replacingOccurrences(of: "-", with: "_")
    }
}
