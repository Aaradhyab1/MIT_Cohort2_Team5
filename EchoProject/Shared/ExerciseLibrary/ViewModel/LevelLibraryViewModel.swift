// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Builds a level's sections and rows from the content data with each exercise's progress.
@Observable
@MainActor
final class LevelLibraryViewModel {

    enum State: Equatable {
        case loading
        case ready(title: String, sections: [Section])
        case error(String)
    }

    struct Section: Identifiable, Hashable {
        let id: String
        let title: String?
        var rows: [Row]
    }

    struct Row: Identifiable, Hashable {
        let id: String
        let title: String
        let illustration: String
        let completedCount: Int
        let targetCount: Int

        var fraction: Double {
            guard targetCount > 0 else { return 0 }
            return min(Double(completedCount) / Double(targetCount), 1)
        }

        var countText: String { "\(completedCount) / \(targetCount)" }

        var accessibilityProgress: String { "\(completedCount) of \(targetCount) done" }
    }

    let levelId: String
    private(set) var state: State = .loading

    private let content: any ContentRepository
    private let progress: any ProgressRepository
    private let router: AppRouter

    init(
        levelId: String,
        content: any ContentRepository,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        self.levelId = levelId
        self.content = content
        self.progress = progress
        self.router = router
        load()
    }

    func load() {
        guard let level = content.level(id: levelId) else {
            state = .error("This level could not be found.")
            return
        }

        var sections: [Section] = []
        for exercise in content.exercises(inLevel: levelId) {
            let row = makeRow(for: exercise)
            if let last = sections.last, last.title == exercise.collection {
                sections[sections.count - 1].rows.append(row)
            } else {
                let id = exercise.collection ?? "ungrouped-\(sections.count)"
                sections.append(Section(id: id, title: exercise.collection, rows: [row]))
            }
        }
        state = .ready(title: level.title, sections: sections)
    }

    // Opens How to play for the tapped exercise.
    func didTap(_ row: Row) {
        router.go(.beforeYouStart(exerciseId: row.id))
    }

    private func makeRow(for exercise: Exercise) -> Row {
        let current = progress.progress(for: exercise.id)
        return Row(
            id: exercise.id,
            title: exercise.title,
            illustration: exercise.illustration,
            completedCount: current.completedCount,
            targetCount: current.targetCount
        )
    }
}
