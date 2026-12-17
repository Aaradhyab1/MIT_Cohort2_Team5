// Foundation: Apple's base library of common types and utilities.
import Foundation

// One day in the weekly streak: practised, missed, today or ahead.
struct ProgressWeekDay: Identifiable, Hashable {
    enum State: Hashable {
        case practiced
        case missed
        case today
        case upcoming
    }

    let id: Int
    let letter: String
    let name: String
    let state: State
}
