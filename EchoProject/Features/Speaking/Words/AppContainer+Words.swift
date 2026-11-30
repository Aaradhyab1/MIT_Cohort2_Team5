import Foundation

/// ViewModel factories for Speaking — Words.
///
/// Every screen folder has its own factory file, so a teammate adding or changing a
/// screen only edits files inside their own folder.
extension AppContainer { /// Adds code to the existing AppContainer type without changing its original definition
    func makeWordsPracticeViewModel(exerciseId: String) -> WordsPracticeViewModel {
        WordsPracticeViewModel(exerciseId: exerciseId, content: content, recording: recording,
                               speech: speech, voice: voice, progress: progress, router: router)
    } /// Creates the view model and passes in the exercise ID, content, recording, speech, voice, progress, and navigation tools that AppContainer provides.
}
