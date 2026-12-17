import Foundation

// The app's recurring characters, used as speakers in exercises.
enum EchoCharacter: String, Codable, Hashable, CaseIterable {
    case echo
    case pip
    case mia
    case leo
    case zoe
}
