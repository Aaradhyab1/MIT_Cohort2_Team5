// Foundation: for Date.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Works out the recommended level from the Quick Check (or profile) and the child's hearing age, then reveals it step by step.
@Observable
@MainActor
final class QuickCheckResultViewModel {
    let levelCount: Int
    let recommendation: LevelRecommendation?
    let hearingAgeNote: String?

    private(set) var revealedStep = 1
    private(set) var isContinueVisible = false

    var isScoringInfoPresented = false
    let answerValueRows: [ScoringRow] = [
        ScoringRow(label: "Has the skill", value: "2 points"),
        ScoringRow(label: "Getting there", value: "1 point"),
        ScoringRow(label: "Not yet", value: "0 points")
    ]
    let placementRows: [ScoringRow]

    private let router: AppRouter
    private let profile: any ProfileRepository
    private let stepDelay: Duration

    init(
        router: AppRouter,
        content: any ContentRepository,
        profile: any ProfileRepository,
        stepDelay: Duration = .milliseconds(650),
        now: Date = Date()
    ) {
        self.router = router
        self.profile = profile
        self.stepDelay = stepDelay

        let levels = content.levels(for: .listening)
        levelCount = levels.count
        let scored = profile.quickCheckResult()?.recommendedLevel
            ?? profile.currentProfile()?.recommendedLevel
            ?? 1
        let hearingMonths = HearingAge.months(from: profile.currentProfile()?.activationDate, to: now)
        let isEarlyListener = (hearingMonths ?? Int.max) < HearingAge.earlyListeningMonths
        let recommended = isEarlyListener ? 1 : scored
        hearingAgeNote = isEarlyListener && scored > 1
            ? "Since your child\u{2019}s implant was switched on recently, we\u{2019}ll gently start at Level 1."
            : nil
        recommendation = levels.first { $0.order == recommended }.map(LevelRecommendation.init)

        let questions = content.quickCheckQuestions()
        placementRows = levels.map { level in
            let numbers = questions.indices
                .filter { questions[$0].levelOrder == level.order }
                .map { $0 + 1 }
            return ScoringRow(
                label: "Level \(level.order) \u{00B7} \(level.title)",
                value: Self.questionRange(numbers)
            )
        }
    }

    private static func questionRange(_ numbers: [Int]) -> String {
        guard let first = numbers.first, let last = numbers.last else { return "" }
        return first == last ? "Question \(first)" : "Questions \(first)\u{2013}\(last)"
    }

    var progressDescription: String {
        "Level \(revealedStep) of \(levelCount)"
    }

    func didAppear(reduceMotion: Bool) async {
        let target = recommendation?.number ?? 1
        guard revealedStep < target || !isContinueVisible else { return }

        if reduceMotion {
            revealedStep = target
            isContinueVisible = true
            return
        }

        do {
            while revealedStep < target {
                try await Task.sleep(for: stepDelay)
                revealedStep += 1
            }
            try await Task.sleep(for: stepDelay)
            isContinueVisible = true
        } catch {
        }
    }

    func didTapScoringInfo() {
        isScoringInfoPresented = true
    }

    func didCloseScoringInfo() {
        isScoringInfoPresented = false
    }

    // Saves the recommended level and finishes onboarding.
    func didTapContinue() {
        var child = profile.currentProfile() ?? ChildProfile()
        child.recommendedLevel = recommendation?.number ?? 1
        child.levelStartedAt = Date()
        child.onboardingCompleted = true
        profile.save(child)
        router.finishOnboarding()
    }
}
