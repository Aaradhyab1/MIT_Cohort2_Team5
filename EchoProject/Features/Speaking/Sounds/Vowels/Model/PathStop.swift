// Foundation: Apple's base library of common types and utilities.
import Foundation

// How a stop on the path looks: waiting, reached with a star, or try again.
enum PathStop: Equatable {
    case waiting
    case reached
    case tryAgain
}
