// Foundation: Apple's base library of common types and utilities.
import Foundation

// One skill and how solid it is.
struct ProgressSkill: Identifiable, Hashable {
    enum Status: Hashable {
        case goingStrong
        case growing

        var title: String {
            switch self {
            case .goingStrong: "Going strong"
            case .growing: "Growing"
            }
        }
    }

    let id: String
    let name: String
    let symbol: String
    let accent: ProgressAccent
    let score: Double

    var status: Status { score >= 0.75 ? .goingStrong : .growing }

    var stage: SkillStage { SkillStage(score: score) }
}
