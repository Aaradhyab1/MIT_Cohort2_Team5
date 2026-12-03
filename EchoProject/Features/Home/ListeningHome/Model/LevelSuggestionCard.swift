import Foundation

/// Words for the level nudge on Listening home. Written for the parent,
/// kept warm: nothing is lost, and the child can come back any time.
struct LevelSuggestionCard: Equatable {
    let suggestion: LevelSuggestion
    let title: String
    let message: String
    let acceptTitle: String
    let declineTitle: String
    let targetLevel: Int

    init(suggestion: LevelSuggestion, childName: String?) {
        self.suggestion = suggestion
        let name = childName ?? "Your child"
        switch suggestion {
        case let .stepDown(from, to):
            title = "\(name) is finding Level \(from) tricky"
            message = "That's normal. A few days on Level \(to) can build confidence, and Level \(from) will be right here."
            acceptTitle = "Try Level \(to)"
            declineTitle = "Stay on Level \(from)"
            targetLevel = to
        case let .stepUp(from, to):
            title = "Ready for Level \(to)?"
            message = "\(name) is doing great on Level \(from). Take a quick check with Echo!"
            acceptTitle = "Go to Level \(to)"
            declineTitle = "Not yet"
            targetLevel = to
        }
    }
}
