// SwiftUI: builds this file's views and layout.
import SwiftUI

// Maps a Route to its screen, building each screen's ViewModel from the container.
struct RouteDestinationView: View {
    @Environment(AppContainer.self) private var container
    let route: Route

    var body: some View {
        switch route {
        case .childProfile:
            ChildProfileView(vm: container.makeChildProfileViewModel())
        case .choosePath:
            ChoosePathView(vm: container.makeChoosePathViewModel())
        case .quickCheck:
            QuickCheckView(vm: container.makeQuickCheckViewModel())
        case .quickCheckResult:
            QuickCheckResultView(vm: container.makeQuickCheckResultViewModel())

        case .levelLibrary(let levelId):
            LevelLibraryView(vm: container.makeLevelLibraryViewModel(levelId: levelId))
        case .exerciseCollection(let levelId, let collection):
            ExerciseCollectionView(vm: container.makeExerciseCollectionViewModel(levelId: levelId, collection: collection))
        case .beforeYouStart(let exerciseId):
            BeforeYouStartView(vm: container.makeBeforeYouStartViewModel(exerciseId: exerciseId))
        case .exercise(let exerciseId):
            exerciseScreen(for: exerciseId)
        case .completion(let exerciseId, let outcome):
            CompletionView(vm: container.makeCompletionViewModel(exerciseId: exerciseId, outcome: outcome))
        case .comprehensionHub:
            ComprehensionHubView(vm: container.makeComprehensionHubViewModel())
        case .earlierLevels(let order):
            EarlierLevelsView(vm: container.makeEarlierLevelsViewModel(beforeLevel: order))

        case .profile:
            ProfileOverviewView(vm: container.makeProfileOverviewViewModel())
        case .settings:
            SettingsView(vm: container.makeSettingsViewModel())

        case .listeningProgress:
            ListeningProgressView(vm: container.makeListeningProgressViewModel())
        case .speakingProgress:
            SpeakingProgressView(vm: container.makeSpeakingProgressViewModel())
        }
    }

    // Picks the game screen from the exercise's type (and level, for Speaking) in the content data.
    @ViewBuilder
    private func exerciseScreen(for exerciseId: String) -> some View {
        switch container.exerciseType(for: exerciseId) {
        case .listenAndRespond:
            ListenAndRespondView(vm: container.makeListenAndRespondViewModel(exerciseId: exerciseId))
        case .oddOneOut:
            OddOneOutView(vm: container.makeOddOneOutViewModel(exerciseId: exerciseId))
        case .pictureChoice:
            PictureChoiceView(vm: container.makePictureChoiceViewModel(exerciseId: exerciseId))
        case .storyPlayer:
            StoryPlayerView(vm: container.makeStoryPlayerViewModel(exerciseId: exerciseId))
        case .ordering, .matching:
            PlaceholderScreen(title: "Play these inside a story", note: exerciseId)

        case .listenAndRecord:
            if exerciseId.hasPrefix("sounds.") {
                VowelPracticeView(vm: container.makeVowelPracticeViewModel(exerciseId: exerciseId))
            } else if container.levelId(for: exerciseId) == "speaking.words" {
                WordsPracticeView(vm: container.makeWordsPracticeViewModel(exerciseId: exerciseId))
            } else {
                SoundsPracticeView(vm: container.makeSoundsPracticeViewModel(exerciseId: exerciseId))
            }
        case .readAlong:
            SentencesPracticeView(vm: container.makeSentencesPracticeViewModel(exerciseId: exerciseId))
        case .conversation:
            ConversationView(vm: container.makeConversationViewModel(exerciseId: exerciseId))

        case nil:
            PlaceholderScreen(title: "Exercise not found", note: exerciseId)
        }
    }
}
