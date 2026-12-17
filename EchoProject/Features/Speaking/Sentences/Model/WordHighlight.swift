import Foundation

// Colour state of a word chip while reading: unread, current, correct or missed.
enum WordHighlight: Equatable {
    case none
    case read
    case incorrect
    case current
}
