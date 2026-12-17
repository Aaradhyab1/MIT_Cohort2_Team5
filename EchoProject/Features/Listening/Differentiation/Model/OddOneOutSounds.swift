// Foundation: Apple's base library of common types and utilities.
import Foundation

// What one friend says, as plain text or a sound written in IPA.
struct OddOneOutSound: Equatable {
    let text: String
    let ipa: String?
    let slowly: Bool
}

// The sound sets for each round, where one friend's sound is different.
enum OddOneOutSounds {
    private struct Contrast {
        let shared: OddOneOutSound
        let different: OddOneOutSound
    }

    private static let rounds: [Contrast] = [
        Contrast(
            shared: OddOneOutSound(text: "hello", ipa: nil, slowly: false),
            different: OddOneOutSound(text: "hi", ipa: nil, slowly: false)
        ),
        Contrast(
            shared: OddOneOutSound(text: "apple", ipa: nil, slowly: false),
            different: OddOneOutSound(text: "banana", ipa: nil, slowly: false)
        )
    ]

    static func saysWords(exerciseId: String) -> Bool {
        exerciseId == "differentiation.odd-sound-out"
    }

    static func sound(exerciseId: String, roundIndex: Int, isOdd: Bool) -> OddOneOutSound {
        if exerciseId == "differentiation.odd-sound-out" {
            let contrast = rounds[roundIndex % rounds.count]
            return isOdd ? contrast.different : contrast.shared
        }

        let syllables: [(String, String)] = [("bah", "dah"), ("moo", "mee"), ("pah", "tah")]
        let pair = syllables[roundIndex % syllables.count]
        if exerciseId == "differentiation.fast-or-slow" {
            return OddOneOutSound(text: "\(pair.0), \(pair.0)", ipa: nil, slowly: !isOdd)
        }
        return OddOneOutSound(text: isOdd ? pair.1 : pair.0, ipa: nil, slowly: true)
    }
}
