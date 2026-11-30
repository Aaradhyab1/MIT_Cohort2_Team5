import Foundation
import Observation

/// Level 4 "Sound Comprehension": four category tiles in a 2 × 2 grid.
/// Stories opens the story list; the other three look the same but do nothing yet.
@Observable
@MainActor
final class ComprehensionHubViewModel {
    static let levelId = "listening.comprehension"

    let title = "Sound Comprehension"
    private(set) var categories: [ComprehensionCategory] = []

    private let content: any ContentRepository
    private let progress: any ProgressRepository
    private let router: AppRouter

    init(content: any ContentRepository, progress: any ProgressRepository, router: AppRouter) {
        self.content = content
        self.progress = progress
        self.router = router
        load()
    }

    /// Called on appear too, so the counts are fresh after playing a story.
    func load() {
        categories = [
            category(id: "stories", title: "Stories", image: "img_comprehension_stories", collection: "Stories"),
            category(id: "everyday-sounds", title: "Everyday Sounds", image: "img_comprehension_everyday_sounds"),
            category(id: "instructions", title: "Instructions", image: "img_comprehension_instructions"),
            category(id: "questions", title: "Questions", image: "img_comprehension_questions"),
        ]
    }

    func didTap(_ category: ComprehensionCategory) {
        guard let collection = category.collection else { return }
        router.go(.exerciseCollection(levelId: Self.levelId, collection: collection))
    }

    func didTapBack() {
        router.back()
    }

    /// Adds up the "x / 10" progress of every exercise in the collection.
    private func category(id: String, title: String, image: String, collection: String? = nil) -> ComprehensionCategory {
        var item = ComprehensionCategory(id: id, title: title, imageName: image, collection: collection)
        if let collection {
            item.target = 0
            let exercises = content.exercises(inLevel: Self.levelId).filter { $0.collection == collection }
            for exercise in exercises {
                let p = progress.progress(for: exercise.id)
                item.completed += p.completedCount
                item.target += p.targetCount
            }
        }
        return item
    }
}
