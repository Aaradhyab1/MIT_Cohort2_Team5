// Foundation: for Date, Calendar and DateComponents.
import Foundation
// Testing: Swift Testing's @Test and #expect for these unit tests.
import Testing
// EchoProject: @testable gives these tests access to the app's internal types.
@testable import EchoProject

// Time-of-day greeting.
@MainActor
struct GreetingTests {
    private func at(_ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 25, hour: hour, minute: minute))!
    }

    @Test func followsTheFigmaTimeRanges() {
        #expect(Greeting.text(for: at(5)) == "Good morning")
        #expect(Greeting.text(for: at(11, 59)) == "Good morning")
        #expect(Greeting.text(for: at(12)) == "Good afternoon")
        #expect(Greeting.text(for: at(16, 59)) == "Good afternoon")
        #expect(Greeting.text(for: at(17)) == "Good evening")
        #expect(Greeting.text(for: at(4, 59)) == "Good evening")
    }
}

// Listening home cards, suggestions and where each tap navigates.
@MainActor
struct ListeningHomeViewModelTests {
    private func makeViewModel(level: Int = 3, router: AppRouter = AppRouter(isOnboardingComplete: true)) -> ListeningHomeViewModel {
        let content = InMemoryContentRepository()
        return ListeningHomeViewModel(
            content: content,
            profile: InMemoryProfileRepository(profile: ChildProfile(recommendedLevel: level, onboardingCompleted: true)),
            progress: InMemoryProgressRepository(content: content),
            router: router
        )
    }

    @Test func todaysPracticeIsTheLevelsFirstExercise() {
        let vm = makeViewModel()

        #expect(vm.todaysPractice?.exerciseId == "identification.animals")
        #expect(vm.todaysPractice?.badgeText == "You're at Level 3")
        #expect(vm.todaysPractice?.countText == "10 sounds")
    }

    @Test func categoriesLeaveOutTodaysOne() {
        let vm = makeViewModel()

        #expect(vm.levelTitle == "More exercises from Level 3")
        #expect(vm.categories.map(\.title) == ["Instruments", "Nature", "Objects"])
        #expect(vm.categories.allSatisfy { $0.detailText.isEmpty })
    }

    @Test func levelThreeHeroShowsEcho() {
        let vm = makeViewModel()

        #expect(vm.todaysPractice?.exerciseId == "identification.animals")
        #expect(vm.heroImageName == nil)
    }

    @Test func reviewShowsGamesFromEarlierLevels() {
        let vm = makeViewModel()

        #expect(vm.reviewTitle == "Exercises from Levels 1 and 2")
        #expect(vm.reviewCards.allSatisfy { $0.levelNumber < 3 })
        #expect(vm.reviewCards.count == 11)
    }

    @Test func levelOneHasNothingToReplay() {
        let vm = makeViewModel(level: 1)

        #expect(vm.reviewCards.isEmpty)
    }

    @Test func nextLevelIsLocked() {
        let vm = makeViewModel()

        #expect(vm.upNextLevels.map(\.eyebrow) == ["Up next \u{00B7} Level 4"])
        #expect(vm.upNextLevels.first?.title == "Understand sounds")
        #expect(vm.upNextLevels.first?.detail == "Play 4 more games to unlock.")
    }

    @Test func levelOneShowsEveryLaterLevelLocked() {
        let vm = makeViewModel(level: 1)

        #expect(vm.upNextLevels.map(\.eyebrow) == ["Up next \u{00B7} Level 2", "Level 3", "Level 4"])
        #expect(vm.categories.count == 3)
    }

    @Test func startOpensBeforeYouStart() {
        let router = AppRouter(isOnboardingComplete: true)
        let vm = makeViewModel(router: router)

        vm.didTapStart()

        #expect(router.listeningPath.count == 1)
    }
}

// Speaking home cards and where each tap navigates.
@MainActor
struct SpeakingHomeViewModelTests {
    private func makeViewModel() -> SpeakingHomeViewModel {
        let content = InMemoryContentRepository()
        return SpeakingHomeViewModel(content: content, progress: InMemoryProgressRepository(content: content),
                                     router: AppRouter(isOnboardingComplete: true))
    }

    @Test func startsOnSkillOneSpeechSounds() {
        let vm = makeViewModel()

        #expect(vm.todaysPractice?.badgeText == "You're on Skill 1")
        #expect(vm.todaysPractice?.title == "Speech Sounds")
        #expect(vm.todaysPractice?.countText == "4 sounds")
    }

    @Test func listsTheThreeSkillsAndTheConversation() {
        let vm = makeViewModel()

        #expect(vm.skillCards.map(\.title) == ["Sounds", "Words", "Sentences"])
        #expect(vm.skillCards.first?.meta.hasPrefix("Skill 1 \u{00B7} ") == true)
        #expect(vm.conversation?.exerciseId == "conversation.ice-cream-shop")
    }
}
