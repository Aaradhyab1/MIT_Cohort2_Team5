// Foundation: Apple's base library of common types and utilities.
import Foundation

// One level on the learning path timeline: done, current or locked.
struct ProgressPathStep: Identifiable, Hashable {
    enum State: Hashable {
        case done(note: String)
        case current(completion: Double, note: String)
        case upcoming(note: String)
    }

    let number: Int
    let title: String
    let detail: String?
    let state: State

    var id: Int { number }

    var isDone: Bool {
        if case .done = state { return true }
        return false
    }
}
