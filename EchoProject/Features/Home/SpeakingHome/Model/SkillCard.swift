// Foundation: Apple's base library of common types and utilities.
import Foundation

// One Speaking skill card: Sounds, Words or Sentences, with progress.
struct SkillCard: Identifiable, Hashable {
    let id: String
    let title: String
    let meta: String
    let imageName: String
}
