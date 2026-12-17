// Foundation: for Date.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Builds Speaking home from content and progress, and routes each card to its library or How to play screen.
@Observable
@MainActor
final class SpeakingHomeViewModel {
    private(set) var greeting = ""
    private(set) var todaysPractice: TodaysPractice?
    private(set) var heroImageName: String?
    private(set) var skillCards: [SkillCard] = []
    private(set) var conversation: ConversationInfo?
    private var conversationLevelId: String?

    private let content: any ContentRepository
    private let progress: any ProgressRepository
    private let router: AppRouter
    private let now: () -> Date

    init(
        content: any ContentRepository,
        progress: any ProgressRepository,
        router: AppRouter,
        now: @escaping () -> Date = Date.init
    ) {
        self.content = content
        self.progress = progress
        self.router = router
        self.now = now
        refresh()
    }

    func refresh() {
        greeting = Greeting.text(for: now())

        let levels = content.levels(for: .speaking)
        let practiceLevels = levels.filter { content.exercises(inLevel: $0.id).first?.type != .conversation }
        let conversationLevel = levels.first { content.exercises(inLevel: $0.id).first?.type == .conversation }
        conversationLevelId = conversationLevel?.id

        let current = practiceLevels.first { level in
            content.exercises(inLevel: level.id).contains { !progress.progress(for: $0.id).isComplete }
        } ?? practiceLevels.first

        if let current {
            let exercises = content.exercises(inLevel: current.id)
            let pick = exercises.first { isInProgress($0.id) }
                ?? exercises.first { !progress.progress(for: $0.id).isComplete }
                ?? exercises.first
            todaysPractice = pick.map { exercise in
                TodaysPractice(
                    exerciseId: exercise.id,
                    badgeNumber: current.order,
                    badgeText: "You're on Skill \(current.order)",
                    title: SpeakingSkillCopy.heroTitle(forSkill: current.order),
                    summary: SpeakingSkillCopy.heroSummary(forSkill: current.order),
                    minutesText: "\(exercise.durationMinutes) min",
                    countText: "\(exercises.count) \(SpeakingSkillCopy.itemWord(forSkill: current.order))"
                )
            }
        } else {
            todaysPractice = nil
        }
        heroImageName = current?.order == Self.leoHeroSkill ? nil : todaysPractice?.heroImageName

        skillCards = practiceLevels.map { level in
            let minutes = content.exercises(inLevel: level.id).first?.durationMinutes ?? 5
            return SkillCard(
                id: level.id,
                title: level.title,
                meta: "Skill \(level.order) \u{00B7} \(minutes) min",
                imageName: level.illustration
            )
        }

        if let conversationLevel, let exercise = content.exercises(inLevel: conversationLevel.id).first {
            conversation = ConversationInfo(
                exerciseId: exercise.id,
                title: conversationLevel.title,
                detail: "Put it all together and talk about your day.",
                imageName: conversationLevel.illustration
            )
        } else {
            conversation = nil
        }
    }

    func didTapStart() {
        guard let todaysPractice else { return }
        router.go(.beforeYouStart(exerciseId: todaysPractice.exerciseId))
    }

    func didTapSkill(_ card: SkillCard) {
        router.go(.levelLibrary(levelId: card.id))
    }

    // Start talking opens the conversation's How to play screen.
    func didTapStartTalking() {
        guard let conversation else { return }
        router.go(.beforeYouStart(exerciseId: conversation.exerciseId))
    }

    func didTapSeeAllConversations() {
        guard let conversationLevelId else { return }
        router.go(.levelLibrary(levelId: conversationLevelId))
    }

    func didTapProfile() {
        router.go(.profile)
    }

    private func isInProgress(_ exerciseId: String) -> Bool {
        let p = progress.progress(for: exerciseId)
        return p.completedCount > 0 && !p.isComplete
    }

    private static let leoHeroSkill = 1
}
