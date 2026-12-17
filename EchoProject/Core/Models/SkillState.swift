// Foundation: Apple's base library of common types and utilities.
import Foundation

// How solid a skill is, from just starting to got it, based on recent scores.
enum SkillStage: Int, Comparable, Hashable {
    case justStarting
    case gettingThere
    case gotIt

    init(score: Double) {
        let percent = Int((score * 100).rounded())
        if percent >= ProgressThresholds.gotItPercent { self = .gotIt }
        else if percent >= ProgressThresholds.gettingTherePercent { self = .gettingThere }
        else { self = .justStarting }
    }

    static func < (lhs: SkillStage, rhs: SkillStage) -> Bool { lhs.rawValue < rhs.rawValue }

    var label: String {
        switch self {
        case .justStarting: "Just starting"
        case .gettingThere: "Getting there"
        case .gotIt: "Got it!"
        }
    }
}

// A skill's stage plus the numbers behind it.
struct SkillState: Hashable {
    let id: String
    let score: Double
    let stage: SkillStage
    let sessionCount: Int
}

// A nudge to move up or down a level, shown on Listening home.
enum LevelSuggestion: Equatable {
    case stepDown(from: Int, to: Int)
    case stepUp(from: Int, to: Int)
}

// The score cut-offs and session counts behind the skill stages and suggestions.
enum ProgressThresholds {
    static let gettingTherePercent = 36
    static let gotItPercent = 80
    static let rollingSessions = 5
    static let stepDownSessions = 3
}
