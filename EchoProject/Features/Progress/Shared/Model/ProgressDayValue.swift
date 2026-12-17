import Foundation

// One day's value on a chart; empty for days without practice.
struct ProgressDayValue: Identifiable, Hashable {
    let id: Int
    let letter: String
    let name: String
    let value: Double?
    let isToday: Bool
}
