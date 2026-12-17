// Foundation: Apple's base library of common types and utilities.
import Foundation

// One label and value row on the profile screens.
struct ProfileRow: Identifiable, Hashable {
    var id: String { label }
    let label: String
    let value: String
}
