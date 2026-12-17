// Foundation: for Data.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Drives the hub: builds the four category tiles and opens the Stories list when tapped.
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

    // Data comes from the content repository (which stories exist) and the progress repository (how many were played).
    func load() {
        categories = [
            category(id: "stories", title: "Stories", image: "img_comprehension_stories", collection: "Stories"),
            category(id: "everyday-sounds", title: "Everyday Sounds", image: "img_comprehension_everyday_sounds"),
            category(id: "instructions", title: "Instructions", image: "img_comprehension_instructions"),
            category(id: "questions", title: "Questions", image: "img_comprehension_questions"),
        ]
    }

    // Only Stories has a collection, so only it navigates; the router pushes the Stories exercise list.
    func didTap(_ category: ComprehensionCategory) {
        guard let collection = category.collection else { return }
        router.go(.exerciseCollection(levelId: Self.levelId, collection: collection))
    }

    func didTapBack() {
        router.back()
    }

    // Adds up completed and target counts of every exercise in the category's collection for its progress bar.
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
