import Foundation
import Observation

/// Listening home: greeting, Today's practice, the current level's categories,
/// games to replay from earlier levels, and the next level (locked).
///
/// Everything is worked out in `refresh()`, which the View calls each time the tab
/// appears, so progress made in an exercise shows straight away.
@Observable
@MainActor
final class ListeningHomeViewModel {
    private(set) var greeting = ""
    private(set) var todaysPractice: TodaysPractice?
    /// Picture above "Start exercise": the exercise's own hero image, or nil for
    /// Echo on his mound (always on Level 3, where Echo looked best).
    private(set) var heroImageName: String?
    private(set) var currentLevelId = ""
    private(set) var levelTitle = ""
    private(set) var levelSubtitle = ""
    private(set) var categories: [PracticeGroup] = []
    /// "Exercises from Levels 1 and 2". Says nothing about having played them, because a
    /// child placed straight into a later level never did.
    private(set) var reviewTitle = ""
    let reviewSubtitle = "Play them any time."
    private(set) var reviewCards: [PracticeGroup] = []
    /// Every level after this one, each as a grey locked card ("Up next · Level 2", 3, 4).
    private(set) var upNextLevels: [UpNextInfo] = []
    /// Parent-facing nudge to try an easier or harder level. nil most of the time.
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

    // MARK: - Building the screen

    func refresh() {
        greeting = Greeting.text(for: now())

        let levels = content.levels(for: .listening)
        guard !levels.isEmpty else { return }
        let wanted = profile.currentProfile()?.recommendedLevel ?? 1
        let current = levels.first { $0.order == wanted } ?? levels[0]
        currentLevelId = current.id

        // Today's practice: always the level's first exercise for now (Level 1 animal,
        // Level 2 odd sound out, Level 3 animals, Level 4 cat and the bird), so the hero
        // stays the same whatever the child plays.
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

        // The level's next few exercises, as round tiles. Today's one is already in the
        // hero card, so the row starts after it. Same layout on every level: at most
        // `tilesPerRow` tiles, the rest are under "See all".
        levelTitle = "More exercises from Level \(current.order)"
        levelSubtitle = ListeningLevelCopy.subtitle(forLevel: current.order)
        let others: [Exercise]
        if let pick, let index = exercises.firstIndex(where: { $0.id == pick.id }) {
            others = Array(exercises[(index + 1)...] + exercises[..<index])
        } else {
            others = exercises
        }
        // Level 4 shows its Comprehension categories (Everyday Sounds, Instructions,
        // Questions) instead; Stories is already the hero card.
        categories = current.id == ComprehensionHubViewModel.levelId
            ? Self.comprehensionCategories(levelId: current.id, levelNumber: current.order)
            : others.prefix(Self.tilesPerRow).map { exerciseGroup($0, in: current) }

        // Every game from the levels before this one, so the child can go back to any of
        // them. Level 1 has none, so the section is hidden there.
        let earlier = levels.filter { $0.order < current.order }
        // Weakest first, so what needs practice is up front. Unplayed games go last.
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

        // Every later level stays locked: the next one until this level's games are done,
        // the ones after it until the level before them is finished.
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

        // Gentle level nudge for the parent, unless they already said "stay".
        // Only shown after a demo child is picked (double-tap the profile button), never on its own.
        let suggestion = showsSuggestions
            ? engine.suggestion(forLevelOrder: current.order, since: profile.currentProfile()?.levelStartedAt)
            : nil
        suggestionCard = (suggestion == dismissedSuggestion ? nil : suggestion).map {
            LevelSuggestionCard(suggestion: $0, childName: profile.currentProfile()?.name)
        }
    }

    // MARK: - Actions

    /// "Try Level 2" / "Go to Level 4": move the child's level and rebuild the screen.
    func didAcceptSuggestion() {
        guard let card = suggestionCard, var child = profile.currentProfile() else { return }
        child.recommendedLevel = card.targetLevel
        child.levelStartedAt = now()
        profile.save(child)
        dismissedSuggestion = nil
        showsSuggestions = false   // one nudge per demo pick
        refresh()
    }

    /// "Stay on Level 3" / "Not yet": hide the card until something changes.
    func didDeclineSuggestion() {
        dismissedSuggestion = suggestionCard?.suggestion
        suggestionCard = nil
    }

#if DEBUG
    /// Hidden demo switcher (double-tap the profile button).
    let demoProfiles = DemoProfile.allCases

    func switchDemo(to demo: DemoProfile) {
        profile.save(demo.profile)
        progress.replaceSessions(demo.sessions(now: now()))
        dismissedSuggestion = nil
        showsSuggestions = true
        refresh()
    }
#endif

    func didTapStart() {
        guard let todaysPractice else { return }
        router.go(.beforeYouStart(exerciseId: todaysPractice.exerciseId))
    }

    func didTapGroup(_ group: PracticeGroup) {
        // Level 4's Everyday Sounds / Instructions / Questions open the Comprehension screen.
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

    /// A grey locked level card: opens that level so it can be explored before it's
    /// unlocked. Level 4 has its own category screen; other levels use their library.
    func didTapUpNext(_ upNext: UpNextInfo) {
        if upNext.levelId == ComprehensionHubViewModel.levelId {
            router.go(.comprehensionHub)
        } else {
            router.go(.levelLibrary(levelId: upNext.levelId))
        }
    }

    /// Chevron next to "Exercises from Levels…": every earlier level as dropdowns.
    func didTapEarlierLevels() {
        guard let order = content.levels(for: .listening).first(where: { $0.id == currentLevelId })?.order else { return }
        router.go(.earlierLevels(beforeLevel: order))
    }

    func didTapSeeAll() {
        // Level 4 opens its 2 × 2 Sound Comprehension screen (Stories, Everyday Sounds, …).
        if currentLevelId == ComprehensionHubViewModel.levelId {
            router.go(.comprehensionHub)
            return
        }
        router.go(.levelLibrary(levelId: currentLevelId))
    }

    /// Profile button (single tap): opens the parent Profile (Figma "15 · Profile & Settings").
    func didTapProfile() {
        router.go(.profile)
    }

    // MARK: - Private

    private var dismissedSuggestion: LevelSuggestion?
    /// The "Ready for Level 4?" / "finds Level 3 tricky" pop-up is off unless a demo child
    /// was just picked from the hidden switcher.
    private var showsSuggestions = false

    /// Round tiles in "More exercises from Level N": the same count on every level.
    private static let tilesPerRow = 3

    /// The level whose hero always shows Echo instead of the exercise's picture.
    private static let echoHeroLevel = 3

    /// One tile or card for a single exercise. It opens that exercise directly.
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

    /// Level 4 home tiles: the three Comprehension categories besides Stories
    /// (Stories is already the hero card). Same names as the Sound Comprehension screen;
    /// circle-friendly versions of its pictures.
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

    /// [1, 2] → "Exercises from Levels 1 and 2"; [1, 2, 3] → "Exercises from Levels 1, 2 and 3".
    private static func reviewTitle(for numbers: [Int]) -> String {
        guard let last = numbers.last else { return "" }
        if numbers.count == 1 { return "Exercises from Level \(last)" }
        let firstPart = numbers.dropLast().map(String.init).joined(separator: ", ")
        return "Exercises from Levels \(firstPart) and \(last)"
    }
}
