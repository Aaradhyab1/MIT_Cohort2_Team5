// Foundation: for Date.
import Foundation

// Turns session history into skill stages and level suggestions.
@MainActor
protocol ProgressEngine {
    func skillState(forExercise exerciseId: String) -> SkillState?
    func skillState(forLevel levelId: String) -> SkillState?
    func suggestion(forLevelOrder order: Int, since: Date?) -> LevelSuggestion?
}

extension ProgressEngine {
    func suggestion(forLevelOrder order: Int) -> LevelSuggestion? {
        suggestion(forLevelOrder: order, since: nil)
    }
}

// Reads only the progress repository; suggests stepping down after repeated hard sessions or up when a level is solid.
@MainActor
final class SessionProgressEngine: ProgressEngine {
    private let content: any ContentRepository
    private let progress: any ProgressRepository

    init(content: any ContentRepository, progress: any ProgressRepository) {
        self.content = content
        self.progress = progress
    }

    func skillState(forExercise exerciseId: String) -> SkillState? {
        Self.state(id: exerciseId, sessions: progress.allSessions().filter { $0.exerciseId == exerciseId })
    }

    func skillState(forLevel levelId: String) -> SkillState? {
        Self.state(id: levelId, sessions: sessions(inLevel: levelId))
    }

    func suggestion(forLevelOrder order: Int, since: Date?) -> LevelSuggestion? {
        let levels = content.levels(for: .listening)
        guard let level = levels.first(where: { $0.order == order }) else { return nil }
        let played = sessions(inLevel: level.id).filter { since == nil || $0.startedAt >= since! }
        guard !played.isEmpty else { return nil }
        let recent = played.suffix(ProgressThresholds.stepDownSessions)

        if order > 1, recent.count == ProgressThresholds.stepDownSessions,
           recent.allSatisfy({ SkillStage(score: Self.score($0)) == .justStarting }) {
            return .stepDown(from: order, to: order - 1)
        }
        if Self.state(id: level.id, sessions: played)?.stage == .gotIt,
           levels.contains(where: { $0.order == order + 1 }) {
            return .stepUp(from: order, to: order + 1)
        }
        return nil
    }

    private func sessions(inLevel levelId: String) -> [SessionRecord] {
        let ids = Set(content.exercises(inLevel: levelId).map(\.id))
        return progress.allSessions().filter { ids.contains($0.exerciseId) }
    }

    static func score(_ s: SessionRecord) -> Double {
        s.totalCount > 0 ? Double(s.correctCount) / Double(s.totalCount) : 0
    }

    static func state(id: String, sessions: [SessionRecord]) -> SkillState? {
        let recent = sessions.sorted { $0.startedAt < $1.startedAt }.suffix(ProgressThresholds.rollingSessions)
        let total = recent.reduce(0) { $0 + $1.totalCount }
        guard total > 0 else { return nil }
        let score = Double(recent.reduce(0) { $0 + $1.correctCount }) / Double(total)
        return SkillState(id: id, score: score, stage: SkillStage(score: score), sessionCount: recent.count)
    }
}
