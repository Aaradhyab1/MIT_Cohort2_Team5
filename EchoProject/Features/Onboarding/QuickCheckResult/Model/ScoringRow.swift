// Foundation: Apple's base library of common types and utilities.
import Foundation

// One row in the How scoring works sheet.
struct ScoringRow: Identifiable, Hashable {
    let label: String
    let value: String
    var id: String { label }
}
