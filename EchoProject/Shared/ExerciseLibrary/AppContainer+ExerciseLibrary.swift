// Foundation: Apple's base library of common types and utilities.
import Foundation

// Builds the ViewModels for the exercise lists: a level's library, a collection, and earlier levels.
extension AppContainer {
    func makeLevelLibraryViewModel(levelId: String) -> LevelLibraryViewModel {
        LevelLibraryViewModel(levelId: levelId, content: content, progress: progress, router: router)
    }

    func makeEarlierLevelsViewModel(beforeLevel order: Int) -> EarlierLevelsViewModel {
        EarlierLevelsViewModel(beforeLevel: order, content: content, router: router)
    }

    func makeExerciseCollectionViewModel(levelId: String, collection: String) -> ExerciseCollectionViewModel {
        ExerciseCollectionViewModel(
            levelId: levelId,
            collection: collection,
            content: content,
            progress: progress,
            router: router
        )
    }
}
