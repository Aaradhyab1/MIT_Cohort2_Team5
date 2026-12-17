// Foundation: Apple's base library of common types and utilities.
import Foundation

// One row on the "How it works" list, with a symbol or artwork icon.
struct IntroStep: Identifiable, Hashable {
    enum Icon: Hashable {
        case symbol(String)
        case image(String)
    }

    let id: Int
    let icon: Icon
    let title: String
}
