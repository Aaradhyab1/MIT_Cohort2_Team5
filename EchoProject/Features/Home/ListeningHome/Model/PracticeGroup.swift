// Foundation: Apple's base library of common types and utilities.
import Foundation

// One tile in the home category row: where it leads and how much of it is done.
struct PracticeGroup: Identifiable, Hashable {
    let id: String
    let levelId: String
    let levelNumber: Int
    let title: String
    let collection: String?
    let firstExerciseId: String
    let imageName: String
    let durationMinutes: Int
    var completed: Int
    var target: Int
    var stage: SkillStage? = nil

    var progressFraction: Double {
        target > 0 ? Double(completed) / Double(target) : 0
    }

    var detailText: String {
        if completed == 0 { return "" }
        if completed >= target { return "Done" }
        return "\(completed) of \(target)"
    }

    var metaText: String {
        "Level \(levelNumber) \u{00B7} \(durationMinutes) min"
    }
}
