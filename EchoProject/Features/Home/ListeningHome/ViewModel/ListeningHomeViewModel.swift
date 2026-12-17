// Foundation: for Date.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Builds Listening home from the child's level, content and progress, and routes every tap.
@Observable
@MainActor
final class ListeningHomeViewModel {
    private(set) var greeting = ""
    private(set) var todaysPractice: TodaysPractice?
    private(set) var heroImageName: String?
    private(set) var currentLevelId = ""
    private(set) var levelTitle = ""
    private(set) var levelSubtitle = ""
    private(set) var categories: [PracticeGroup] = []
    private(set) var reviewTitle = ""
    let reviewSubtitle = "Play them any time."
    private(set) var reviewCards: [PracticeGroup] = []
    private(set) var upNextLevels: [UpNextInfo] = []
    private(set) var suggestionCard: LevelSuggestionCard?

    private let content: any ContentRepository
    private let profile: any ProfileRepository
    private let progress: any ProgressRepository
    private let engine: any ProgressEngine
    private let router: AppRouter
    private let now: () -> Date

    init(
        content: any ContentRepository,
        profile: any ProfileRepository,
        progress: any ProgressRepository,
        engine: (any ProgressEngine)? = nil,
        router: AppRouter,
        now: @escaping () -> Date = Date.init
    ) {
        self.content = content
        self.profile = profile
        self.progress = progress
        self.engine = engine ?? SessionProgressEngine(content: content, progress: progress)
        self.router = router
        self.now = now
        refresh()
    }

    // Rebuilds every card when the screen appears, so progress and suggestions are current.
    func refresh() {
        greeting = Greeting.text(for: now())

        let levels = content.levels(for: .listening)
        guard !levels.isEmpty else { return }
        let wanted = profile.currentProfile()?.recommendedLevel ?? 1
        let current = levels.first { $0.order == wanted } ?? levels[0]
        currentLevelId = current.id

        let exercises = content.exercises(inLevel: current.id)
        let pick = exercises.first
        todaysPractice = pick.map { exercise in
            TodaysPractice(
                exerciseId: exercise.id,
                badgeNumber: current.order,
                badgeText: "You're at Level \(current.order)",
                title: exercise.title,
                summary: exercise.summary,
                minutesText: "\(exercise.durationMinutes) min",
                countText: "\(exercise.repetitions) \(ExerciseInstructions.forType(exercise.type).itemWord)"
            )
        }

        heroImageName = current.order == Self.echoHeroLevel ? nil : todaysPractice?.heroImageName

        levelTitle = "More exercises from Level \(current.order)"
        levelSubtitle = ListeningLevelCopy.subtitle(forLevel: current.order)
        let others: [Exercise]
        if let pick, let index = exercises.firstIndex(where: { $0.id == pick.id }) {
            others = Array(exercises[(index + 1)...] + exercises[..<index])
        } else {
            others = exercises
        }
        categories = current.id == ComprehensionHubViewModel.levelId
            ? Self.comprehensionCategories(levelId: current.id, levelNumber: current.order)
            : others.prefix(Self.tilesPerRow).map { exerciseGroup($0, in: current) }

        let earlier = levels.filter { $0.order < current.order }
        reviewCards = earlier.flatMap { level in
            content.exercises(inLevel: level.id).map { exerciseGroup($0, in: level) }
        }
            .enumerated()
            .sorted { a, b in
                let ra = a.element.stage?.rawValue ?? Int.max
                let rb = b.element.stage?.rawValue ?? Int.max
                return ra != rb ? ra < rb : a.offset < b.offset
            }
            .map(\.element)
        reviewTitle = Self.reviewTitle(for: Array(Set(reviewCards.map(\.levelNumber))).sorted())

        let remaining = exercises.filter { !progress.progress(for: $0.id).isComplete }.count
        upNextLevels = levels
            .filter { $0.order > current.order }
            .sorted { $0.order < $1.order }
            .map { later in
                let isNext = later.order == current.order + 1
                return UpNextInfo(
                    levelId: later.id,
                    eyebrow: (isNext ? "Up next \u{00B7} " : "") + "Level \(later.order)",
                    title: ListeningLevelCopy.title(forLevel: later.order),
                    detail: isNext
                        ? "Play \(remaining) more game\(remaining == 1 ? "" : "s") to unlock."
                        : "Unlocks after Level \(later.order - 1).",
                    imageName: later.illustration
                )
            }

        let suggestion = showsSuggestions
            ? engine.suggestion(forLevelOrder: current.order, since: profile.currentProfile()?.levelStartedAt)
            : nil
        suggestionCard = (suggestion == dismissedSuggestion ? nil : suggestion).map {
            LevelSuggestionCard(suggestion: $0, childName: profile.currentProfile()?.name)
        }
    }

    // Accepting a suggestion saves the new level to the child's profile.
    func didAcceptSuggestion() {
        guard let card = suggestionCard, var child = profile.currentProfile() else { return }
        child.recommendedLevel = card.targetLevel
        child.levelStartedAt = now()
        profile.save(child)
        dismissedSuggestion = nil
        showsSuggestions = false
        refresh()
    }

    func didDeclineSuggestion() {
        dismissedSuggestion = suggestionCard?.suggestion
        suggestionCard = nil
    }

#if DEBUG
    let demoProfiles = DemoProfile.allCases

    func switchDemo(to demo: DemoProfile) {
        profile.save(demo.profile)
        progress.replaceSessions(demo.sessions(now: now()))
        dismissedSuggestion = nil
        showsSuggestions = true
        refresh()
    }
#endif

    // Today's practice opens its How to play screen.
    func didTapStart() {
        guard let todaysPractice else { return }
        router.go(.beforeYouStart(exerciseId: todaysPractice.exerciseId))
    }

    // Comprehension opens its hub, collections open their list, single exercises open How to play.
    func didTapGroup(_ group: PracticeGroup) {
        if group.id.hasPrefix(Self.comprehensionPrefix) {
            router.go(.comprehensionHub)
            return
        }
        if let collection = group.collection {
            router.go(.exerciseCollection(levelId: group.levelId, collection: collection))
        } else {
            router.go(.beforeYouStart(exerciseId: group.firstExerciseId))
        }
    }

    func didTapUpNext(_ upNext: UpNextInfo) {
        if upNext.levelId == ComprehensionHubViewModel.levelId {
            router.go(.comprehensionHub)
        } else {
            router.go(.levelLibrary(levelId: upNext.levelId))
        }
    }

    // Opens the list of earlier levels to replay.
    func didTapEarlierLevels() {
        guard let order = content.levels(for: .listening).first(where: { $0.id == currentLevelId })?.order else { return }
        router.go(.earlierLevels(beforeLevel: order))
    }

    func didTapSeeAll() {
        if currentLevelId == ComprehensionHubViewModel.levelId {
            router.go(.comprehensionHub)
            return
        }
        router.go(.levelLibrary(levelId: currentLevelId))
    }

    func didTapProfile() {
        router.go(.profile)
    }

    private var dismissedSuggestion: LevelSuggestion?
    private var showsSuggestions = false

    private static let tilesPerRow = 3

    private static let echoHeroLevel = 3

    private func exerciseGroup(_ exercise: Exercise, in level: Level) -> PracticeGroup {
        let p = progress.progress(for: exercise.id)
        return PracticeGroup(
            id: exercise.id,
            levelId: level.id,
            levelNumber: level.order,
            title: exercise.title,
            collection: nil,
            firstExerciseId: exercise.id,
            imageName: exercise.illustration,
            durationMinutes: exercise.durationMinutes,
            completed: p.completedCount,
            target: p.targetCount,
            stage: engine.skillState(forExercise: exercise.id)?.stage
        )
    }

    private static let comprehensionPrefix = "comprehension.category."
    private static func comprehensionCategories(levelId: String, levelNumber: Int) -> [PracticeGroup] {
        [("everyday-sounds", "Everyday Sounds", "ex_comprehension_everyday_sounds"),
         ("instructions", "Instructions", "ex_comprehension_instructions"),
         ("questions", "Questions", "ex_comprehension_questions")]
            .map { id, title, image in
                PracticeGroup(
                    id: comprehensionPrefix + id, levelId: levelId, levelNumber: levelNumber,
                    title: title, collection: nil, firstExerciseId: "",
                    imageName: image, durationMinutes: 5, completed: 0, target: 10
                )
            }
    }

    private static func reviewTitle(for numbers: [Int]) -> String {
        guard let last = numbers.last else { return "" }
        if numbers.count == 1 { return "Exercises from Level \(last)" }
        let firstPart = numbers.dropLast().map(String.init).joined(separator: ", ")
        return "Exercises from Levels \(firstPart) and \(last)"
    }
}
