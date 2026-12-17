// Foundation: Apple's base library of common types and utilities.
import Foundation

// One onboarding question about what the child can already hear.
struct QuickCheckQuestion: Codable, Identifiable, Hashable {
    let id: String
    let text: String
    let levelOrder: Int
    var hint: String? = nil
    var choices: [String]? = nil
}

// The parent's answer to a question, each worth points.
enum QuickCheckAnswer: String, Codable, Hashable, CaseIterable {
    case often
    case sometimes
    case never
}

// The answers and the level they point to.
struct QuickCheckResult: Codable, Hashable {
    var answers: [String: QuickCheckAnswer]
    var recommendedLevel: Int
}

