// Foundation: Apple's base library of common types and utilities.
import Foundation

// One number in a learning path's stats row.
struct ProgressPathStat: Identifiable, Hashable {
    let value: String
    let label: String

    var id: String { label }
}
