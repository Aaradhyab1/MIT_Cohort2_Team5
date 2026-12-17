// Foundation: Apple's base library of common types and utilities.
import Foundation

// A highlight from recent speaking practice.
struct ProgressSpeechMoment: Identifiable, Hashable {
    let id: String
    let glyph: String
    let accent: ProgressAccent
    let title: String
    let detail: String
}
