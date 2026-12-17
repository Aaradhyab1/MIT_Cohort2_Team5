// Foundation: for Date, UUID and Calendar.
import Foundation
// Testing: Swift Testing's @Test and #expect for these unit tests.
import Testing
// EchoProject: @testable gives these tests access to the app's internal types.
@testable import EchoProject

// Skill stages and level up or down suggestions from session history.
@MainActor
struct ProgressEngineTests {
    private let now = Date()

    private func record(_ id: String, daysAgo: Int, _ correct: Int, _ total: Int) -> SessionRecord {
        SessionRecord(id: UUID(), exerciseId: id,
                      startedAt: Calendar.current.date(byAdding: .day, value: -daysAgo, to: now)!,
                      correctCount: correct, totalCount: total, outcome: nil)
    }

    private func make(_ demo: DemoProfile) -> (ListeningHomeViewModel, InMemoryProgressRepository) {
        let content = InMemoryContentRepository()
        let progress = InMemoryProgressRepository(content: content)
        let profile = InMemoryProfileRepository(profile: demo.profile)
        let vm = ListeningHomeViewModel(content: content, profile: profile, progress: progress,
                                        router: AppRouter(isOnboardingComplete: true), now: { now })
        vm.switchDemo(to: demo)
        return (vm, progress)
    }

    @Test func stagesFollowTheThresholds() {
        #expect(SkillStage(score: 0.35) == .justStarting)
        #expect(SkillStage(score: 0.36) == .gettingThere)
        #expect(SkillStage(score: 0.79) == .gettingThere)
        #expect(SkillStage(score: 0.80) == .gotIt)
        #expect(SessionProgressEngine.state(id: "x", sessions: [record("x", daysAgo: 1, 1, 4)])?.stage == .justStarting)
        #expect(SessionProgressEngine.state(id: "x", sessions: []) == nil)
    }

    @Test func noNudgeWithoutTheDemoSwitcher() {
        let content = InMemoryContentRepository()
        let vm = ListeningHomeViewModel(
            content: content,
            profile: InMemoryProfileRepository(profile: DemoProfile.riya.profile),
            progress: InMemoryProgressRepository(content: content, sessions: DemoProfile.riya.sessions(now: now)),
            router: AppRouter(isOnboardingComplete: true))
        #expect(vm.suggestionCard == nil)
    }

    @Test func aaravSeesNoNudge() {
        let (vm, _) = make(.aarav)
        #expect(vm.suggestionCard == nil)
    }

    @Test func riyaGetsAGentleStepDown() {
        let (vm, _) = make(.riya)
        let card = try! #require(vm.suggestionCard)
        #expect(card.suggestion == .stepDown(from: 3, to: 2))
        #expect(card.title == "Riya finds Level 3 tricky")
        #expect(card.acceptTitle == "Try Level 2")
        #expect(card.declineTitle == "Stay on Level 3")
    }

    @Test func tryingLevel2MovesRiyaDown() {
        let (vm, _) = make(.riya)
        vm.didAcceptSuggestion()
        #expect(vm.todaysPractice?.badgeNumber == 2)
        #expect(vm.suggestionCard == nil)
    }

    @Test func stayingHidesTheCard() {
        let (vm, _) = make(.riya)
        vm.didDeclineSuggestion()
        vm.refresh()
        #expect(vm.suggestionCard == nil)
    }

    @Test func oneGoodRoundFlipsRiyaToGettingThere() {
        let engine = { (p: InMemoryProgressRepository) in
            SessionProgressEngine(content: InMemoryContentRepository(), progress: p)
        }
        let (vm, progress) = make(.riya)
        #expect(engine(progress).skillState(forExercise: "identification.animals")?.stage == .justStarting)
        progress.finish(exerciseId: "identification.animals", correct: 3, total: 4)
        #expect(engine(progress).skillState(forExercise: "identification.animals")?.stage == .gettingThere)
        vm.refresh()
        #expect(vm.suggestionCard == nil)
    }

    @Test func reviewCardsPutWeakestFirst() {
        let (aarav, _) = make(.aarav)
        let stages = aarav.reviewCards.compactMap(\.stage)
        #expect(stages == stages.sorted())
    }

    @Test func riyasProgressTabShowsTheStruggle() async throws {
        let content = InMemoryContentRepository()
        let progress = InMemoryProgressRepository(content: content, sessions: DemoProfile.riya.sessions(now: now))
        let service = SessionProgressReportService(
            content: content, progress: progress,
            profile: InMemoryProfileRepository(profile: DemoProfile.riya.profile),
            engine: SessionProgressEngine(content: content, progress: progress))
        let report = try await service.listening()
        #expect(report.skills.last?.stage == .justStarting)
        #expect(report.footnote.contains("Level 2"))
        #expect(report.weeklyAccuracy < 0.6)
    }

    @Test func justChosenLevelGetsNoNudge() {
        let content = InMemoryContentRepository()
        let progress = InMemoryProgressRepository(content: content, sessions: DemoProfile.aarav.sessions(now: now))
        var child = DemoProfile.aarav.profile
        child.recommendedLevel = 1
        child.levelStartedAt = now
        let vm = ListeningHomeViewModel(content: content, profile: InMemoryProfileRepository(profile: child),
                                        progress: progress, router: AppRouter(isOnboardingComplete: true))
        #expect(vm.suggestionCard == nil)
    }
}
