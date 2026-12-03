import Foundation

/// How sure the child is with a skill (a level, or one game). Never shown as a raw count.
///   0–35%  → just starting   (clinically: not present)
///   36–79% → getting there   (clinically: in process)
///   80–100% → got it!        (clinically: acquired)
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

    /// Parent-friendly label for tags on cards and the Progress tab.
    var label: String {
        switch self {
        case .justStarting: "Just starting"
        case .gettingThere: "Getting there"
        case .gotIt: "Got it!"
        }
    }
}

/// The engine's view of one level or one game.
struct SkillState: Hashable {
    let id: String            // level id or exercise id
    let score: Double         // 0…1, rolling over the most recent answers
    let stage: SkillStage
    let sessionCount: Int
}

/// What the engine suggests for the current level. Shown to the parent, never the child.
enum LevelSuggestion: Equatable {
    case stepDown(from: Int, to: Int)
    case stepUp(from: Int, to: Int)
}

/// Every threshold in one place, so they are easy to tune.
enum ProgressThresholds {
    /// 36% and up is "Getting there".
    static let gettingTherePercent = 36
    /// 80% and up is "Got it!".
    static let gotItPercent = 80
    /// The rolling score looks at this many recent sessions.
    static let rollingSessions = 5
    /// This many "Just starting" sessions in a row at the current level suggests a step down.
    static let stepDownSessions = 3
}
