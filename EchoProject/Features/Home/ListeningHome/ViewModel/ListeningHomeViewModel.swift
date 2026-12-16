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
    private(set) var currentLevelId = ""
    private(set) var levelTitle = ""
    private(set) var levelSubtitle = ""
    private(set) var categories: [PracticeGroup] = []
    /// "Exercises from Levels 1 and 2". Says nothing about having played them, because a
    /// child placed straight into a later level never did.
    private(set) var reviewTitle = ""
    let reviewSubtitle = "Play them any time."
    private(set) var reviewCards: [PracticeGroup] = []
    private(set) var upNext: UpNextInfo?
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

        // Today's practice: the exercise in progress in this level, else the first one not finished.
        let exercises = content.exercises(inLevel: current.id)
        let pick = exercises.first { isInProgress($0.id) }
            ?? exercises.first { !progress.progress(for: $0.id).isComplete }
            ?? exercises.first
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

        // This level's other categories. Today's one is already in the hero card, so it
        // is left out here instead of being shown twice.
        levelTitle = "Explore more exercises of Level \(current.order)"
        levelSubtitle = ListeningLevelCopy.subtitle(forLevel: current.order)
        var levelGroups = groups(in: current)
        if let pick {
            levelGroups.removeAll { $0.id == (pick.collection ?? pick.id) }
        }
        categories = current.id == ComprehensionHubViewModel.levelId
            ? Self.comprehensionCategories(levelId: current.id, levelNumber: current.order)
            : levelGroups

        // Replay games from the levels before this one: one card per finished game,
        // so the child can jump straight back into it.
        let earlier = levels.filter { $0.order < current.order }
        // Weakest first, so what needs practice is up front. Unplayed games go last.
        reviewCards = earlier.flatMap { reviewGroups(in: $0) }
            .enumerated()
            .sorted { a, b in
                let ra = a.element.stage?.rawValue ?? Int.max
                let rb = b.element.stage?.rawValue ?? Int.max
                return ra != rb ? ra < rb : a.offset < b.offset
            }
            .map(\.element)
        reviewTitle = Self.reviewTitle(for: Array(Set(reviewCards.map(\.levelNumber))).sorted())

        // The next level stays locked until this level's games are done.
        if let next = levels.first(where: { $0.order == current.order + 1 }) {
            let remaining = exercises.filter { !progress.progress(for: $0.id).isComplete }.count
            upNext = UpNextInfo(
                levelId: next.id,
                eyebrow: "Up next \u{00B7} Level \(next.order)",
                title: ListeningLevelCopy.title(forLevel: next.order),
                detail: "Play \(remaining) more game\(remaining == 1 ? "" : "s") to unlock.",
                imageName: next.illustration
            )
        } else {
            upNext = nil
        }

        // Gentle level nudge for the parent, unless they already said "stay".
        let suggestion = engine.suggestion(forLevelOrder: current.order,
                                           since: profile.currentProfile()?.levelStartedAt)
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
        refresh()
    }

    /// "Stay on Level 3" / "Not yet": hide the card until something changes.
    func didDeclineSuggestion() {
        dismissedSuggestion = suggestionCard?.suggestion
        suggestionCard = nil
    }

#if DEBUG
    /// Hidden demo switcher (long-press the profile button).
    let demoProfiles = DemoProfile.allCases

    func switchDemo(to demo: DemoProfile) {
        profile.save(demo.profile)
        progress.replaceSessions(demo.sessions(now: now()))
        dismissedSuggestion = nil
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

    /// The grey "Up next" card: opens the next level so it can be explored before it's
    /// unlocked. Level 4 has its own category screen; other levels use their library.
    func didTapUpNext() {
        guard let upNext else { return }
        if upNext.levelId == ComprehensionHubViewModel.levelId {
            router.go(.comprehensionHub)
        } else {
            router.go(.levelLibrary(levelId: upNext.levelId))
        }
    }

    func didTapSeeAll() {
        router.go(.levelLibrary(levelId: currentLevelId))
    }

    /// Profile button (single tap): opens the parent Profile (Figma "15 · Profile & Settings").
    func didTapProfile() {
        router.go(.profile)
    }

    // MARK: - Private

    private var dismissedSuggestion: LevelSuggestion?

    private func isInProgress(_ exerciseId: String) -> Bool {
        let p = progress.progress(for: exerciseId)
        return p.completedCount > 0 && !p.isComplete
    }

    /// Folds a level's exercises into collections ("Story Hide & Seek") and single games.
    private func groups(in level: Level) -> [PracticeGroup] {
        var result: [PracticeGroup] = []
        var indexByKey: [String: Int] = [:]
        for exercise in content.exercises(inLevel: level.id) {
            let key = exercise.collection ?? exercise.id
            let p = progress.progress(for: exercise.id)
            if let index = indexByKey[key] {
                result[index].completed += p.completedCount
                result[index].target += p.targetCount
            } else {
                indexByKey[key] = result.count
                result.append(PracticeGroup(
                    id: key,
                    levelId: level.id,
                    levelNumber: level.order,
                    title: exercise.collection ?? exercise.title,
                    collection: exercise.collection,
                    firstExerciseId: exercise.id,
                    imageName: exercise.illustration,
                    durationMinutes: exercise.durationMinutes,
                    completed: p.completedCount,
                    target: p.targetCount
                ))
            }
        }
        return result
    }

    /// One card per playable game in a level (not folded into collections),
    /// so "Listen for the Animal" and "Hear the Doorbell" get their own cards.
    private func reviewGroups(in level: Level) -> [PracticeGroup] {
        content.exercises(inLevel: level.id)
            .filter { Self.replayableExerciseIds.contains($0.id) }
            .map { exercise in
                let p = progress.progress(for: exercise.id)
                return PracticeGroup(
                    id: exercise.id,
                    levelId: level.id,
                    levelNumber: level.order,
                    title: exercise.title,
                    collection: nil,            // opens the game itself, not the collection list
                    firstExerciseId: exercise.id,
                    imageName: exercise.illustration,
                    durationMinutes: exercise.durationMinutes,
                    completed: p.completedCount,
                    target: p.targetCount,
                    stage: engine.skillState(forExercise: exercise.id)?.stage
                )
            }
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

    /// Games from earlier levels that are built and ready to replay.
    /// TODO: add more ids here as their screens are finished.
    private static let replayableExerciseIds: Set<String> = [
        "detection.hide-and-seek.animal",       // Level 1 · Listen for the Animal
        "detection.hide-and-seek.doorbell",     // Level 1 · Hear the Doorbell
        "differentiation.odd-sound-out",        // Level 2 · Odd Sound Out
        "identification.animals",               // Level 3 · Animals
        "identification.instruments",           // Level 3 · Instruments
        "identification.nature",                // Level 3 · Nature
        "identification.objects"                // Level 3 · Objects
    ]

    /// [1, 2] → "Exercises from Levels 1 and 2"; [1, 2, 3] → "Exercises from Levels 1, 2 and 3".
    private static func reviewTitle(for numbers: [Int]) -> String {
        guard let last = numbers.last else { return "" }
        if numbers.count == 1 { return "Exercises from Level \(last)" }
        let firstPart = numbers.dropLast().map(String.init).joined(separator: ", ")
        return "Exercises from Levels \(firstPart) and \(last)"
    }
}
