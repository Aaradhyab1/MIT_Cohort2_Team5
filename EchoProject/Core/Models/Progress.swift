// Foundation: for Date and UUID.
import Foundation

// Result shown on the completion screen; the score thresholds are defined here only.
enum Outcome: String, Codable, Hashable, CaseIterable {
    case greatJob
    case almostThere
    case keepPractising

    static func from(correct: Int, total: Int) -> Outcome {
        guard total > 0 else { return .keepPractising }
        let ratio = Double(correct) / Double(total)
        if ratio >= 0.8 { return .greatJob }
        if ratio >= 0.5 { return .almostThere }
        return .keepPractising
    }

    var rank: Int {
        switch self {
        case .keepPractising: return 0
        case .almostThere: return 1
        case .greatJob: return 2
        }
    }

    static func best(_ lhs: Outcome?, _ rhs: Outcome) -> Outcome {
        guard let lhs else { return rhs }
        return lhs.rank >= rhs.rank ? lhs : rhs
    }
}

// One finished play of an exercise: when, and how many answers were right.
struct SessionRecord: Codable, Identifiable, Hashable {
    let id: UUID
    let exerciseId: String
    let startedAt: Date
    var correctCount: Int
    var totalCount: Int
    var outcome: Outcome?
}

// How many times an exercise has been completed, driving the "3 / 10" on cards.
struct ExerciseProgress: Codable, Hashable {
    let exerciseId: String
    var completedCount: Int
    var targetCount: Int
    var bestOutcome: Outcome?

    var isComplete: Bool { completedCount >= targetCount }
}

// Completed exercises out of all exercises in one level.
struct LevelCompletion: Codable, Hashable, Identifiable {
    var id: String { levelId }
    let levelId: String
    let completedExercises: Int
    let totalExercises: Int
}

// Summary of one track for the Progress tab.
struct TrackSummary: Codable, Hashable {
    let track: Track
    let streakDays: Int
    let sessions: Int
    let minutes: Int
    let levels: [LevelCompletion]
}
