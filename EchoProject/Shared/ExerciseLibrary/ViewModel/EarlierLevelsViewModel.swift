import Foundation
import Observation

/// "Earlier levels": every level below the child's current one, each as a dropdown
/// listing its exercises. Opened from the chevron next to "Exercises from Levels 1 and 2".
@Observable
@MainActor
final class EarlierLevelsViewModel {
    struct Section: Identifiable {
        let id: String              // level id
        let title: String           // "Level 1 · Detection"
        let rows: [Row]
    }

    struct Row: Identifiable {
        let id: String              // exercise id
        let title: String
        let summary: String
        let illustration: String
    }

    let title = "Earlier levels"
    private(set) var sections: [Section] = []
    /// Level ids whose dropdown is open. All closed at first.
    private(set) var expanded: Set<String> = []

    private let router: AppRouter

    init(beforeLevel order: Int, content: any ContentRepository, router: AppRouter) {
        self.router = router
        sections = content.levels(for: .listening)
            .filter { $0.order < order }
            .sorted { $0.order < $1.order }
            .map { level in
                Section(
                    id: level.id,
                    title: "Level \(level.order) \u{00B7} \(level.title)",
                    rows: content.exercises(inLevel: level.id).map {
                        Row(id: $0.id, title: $0.title, summary: $0.summary, illustration: $0.illustration)
                    }
                )
            }
    }

    func isExpanded(_ section: Section) -> Bool { expanded.contains(section.id) }

    func didTapSection(_ section: Section) {
        if expanded.contains(section.id) { expanded.remove(section.id) } else { expanded.insert(section.id) }
    }

    func didTapRow(_ row: Row) {
        router.go(.beforeYouStart(exerciseId: row.id))
    }

    func didTapBack() {
        router.back()
    }
}
