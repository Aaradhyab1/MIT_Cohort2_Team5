import Foundation

/// Two children for demos: Aarav is doing well, Riya is finding Level 3 hard.
/// Pick one with `AppContainer.dummy(demo:)`, or long-press the profile button (Debug builds).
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
            // Doing well: Levels 1–2 "Got it!", Level 3 "Getting there" (78%). No nudge.
            return [
                s("detection.hide-and-seek.animal", 6, 2, 2),
                s("detection.hide-and-seek.doorbell", 5, 3, 3),
                s("differentiation.odd-sound-out", 4, 3, 3),
                s("differentiation.odd-sound-out", 3, 4, 5),
                s("identification.animals", 2, 4, 5),
                s("identification.instruments", 1, 3, 4)
            ]
        case .riya:
            // Struggling: Level 3 is "Just starting" (27%), three hard rounds in a row → gentle nudge.
            // Animals is 2 of 8 (25%). One good round (3 of 4) lifts it to 42%: "Getting there",
            // the nudge goes away and the Progress tab numbers go up.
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
