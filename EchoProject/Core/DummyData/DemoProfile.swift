// Foundation: for Date, UUID and Calendar.
import Foundation

// Two demo children with different histories, so demos can show both a confident and a struggling child.
enum DemoProfile: String, CaseIterable, Identifiable {
    case aarav, riya

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }

    var profile: ChildProfile {
        ChildProfile(name: displayName, hearingDevice: .cochlearImplant,
                     recommendedLevel: 3, onboardingCompleted: true)
    }

    func sessions(now: Date = Date()) -> [SessionRecord] {
        func s(_ id: String, _ days: Int, _ correct: Int, _ total: Int) -> SessionRecord {
            let date = Calendar.current.date(byAdding: .day, value: -days, to: now) ?? now
            return SessionRecord(id: UUID(), exerciseId: id, startedAt: date, correctCount: correct,
                                 totalCount: total, outcome: .from(correct: correct, total: total))
        }
        switch self {
        case .aarav:
            return [
                s("detection.hide-and-seek.animal", 6, 2, 2),
                s("detection.hide-and-seek.doorbell", 5, 3, 3),
                s("differentiation.odd-sound-out", 4, 3, 3),
                s("differentiation.odd-sound-out", 3, 4, 5),
                s("identification.animals", 2, 4, 5),
                s("identification.instruments", 1, 3, 4)
            ]
        case .riya:
            return [
                s("detection.hide-and-seek.animal", 6, 2, 3),
                s("detection.hide-and-seek.doorbell", 5, 1, 2),
                s("differentiation.odd-sound-out", 4, 2, 3),
                s("identification.animals", 3, 1, 4),
                s("identification.instruments", 2, 1, 3),
                s("identification.animals", 1, 1, 4)
            ]
        }
    }
}
