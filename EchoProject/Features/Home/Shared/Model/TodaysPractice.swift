import Foundation

/// The exercise in Home's big "Today's practice" card.
struct TodaysPractice: Hashable {
    let exerciseId: String
    let badgeNumber: Int        // number in the badge, e.g. 3
    let badgeText: String       // "You're at Level 3" / "You're on Skill 1"
    let title: String           // "Animals"
    let summary: String         // one line under the title
    let minutesText: String     // "5 min"
    let countText: String       // "10 sounds"

    /// The hero picture for this exercise, named after its id:
    /// "words.one-syllable" → "hero_words_one_syllable". When the image isn't in the
    /// asset catalog yet, the card shows the tab's default art instead.
    var heroImageName: String {
        "hero_" + exerciseId
            .replacingOccurrences(of: ".", with: "_")
            .replacingOccurrences(of: "-", with: "_")
    }
}
