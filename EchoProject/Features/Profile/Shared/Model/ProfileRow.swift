import Foundation

/// One "Label ……… Value" line in a Profile or Settings card, e.g. "Hearing device · Cochlear implant".
struct ProfileRow: Identifiable, Hashable {
    var id: String { label }
    let label: String
    let value: String
}
