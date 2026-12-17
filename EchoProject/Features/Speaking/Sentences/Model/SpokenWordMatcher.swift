// Foundation: Apple's base library of common types and utilities.
import Foundation

// Decides whether a heard word is the passage word, allowing spelling variants, sound-alikes and joined or split words.
enum SpokenWordMatcher {
    static func matches(_ heard: HeardWord, _ expected: String) -> Bool {
        guard !expected.isEmpty else { return false }
        let accepted = variants(of: expected)
        return heard.options.contains { accepted.contains($0) }
    }

    static func joinedWord(_ heard: HeardWord, matches first: String, _ second: String) -> Bool {
        guard !first.isEmpty, !second.isEmpty else { return false }
        return heard.options.contains { option in
            if contractions[option] == [first, second] { return true }
            return variants(of: first).contains { a in variants(of: second).contains { b in a + b == option } }
        }
    }

    static func splitWords(_ first: HeardWord, _ second: HeardWord, match expected: String) -> Bool {
        guard !expected.isEmpty else { return false }
        if let parts = contractions[expected], first.options.contains(parts[0]), second.options.contains(parts[1]) {
            return true
        }
        let accepted = variants(of: expected)
        return first.options.contains { a in second.options.contains { b in accepted.contains(a + b) } }
    }

    static func mayBeStartOf(_ heard: HeardWord, _ expected: String) -> Bool {
        let accepted = variants(of: expected)
        return heard.options.contains { option in
            !option.isEmpty && accepted.contains { $0.count > option.count && $0.hasPrefix(option) }
        }
    }

    static func isFiller(_ heard: HeardWord) -> Bool {
        heard.options.first.map(fillers.contains) ?? false
    }

    static func variants(of word: String) -> Set<String> {
        sameWord[word, default: []].union([word])
    }

    private static let fillers: Set<String> = ["um", "umm", "uh", "uhh", "er", "erm", "hmm", "ah", "mm"]

    private static let groups: [Set<String>] = [
        ["favourite", "favorite"], ["colour", "color"], ["grey", "gray"], ["mum", "mom", "mam", "mummy", "mommy"],
        ["okay", "ok"], ["pyjamas", "pajamas"], ["neighbour", "neighbor"], ["theatre", "theater"],
        ["grandma", "granma", "grandmom"], ["grandpa", "granpa"], ["teddy", "teddie"],
        ["to", "too", "two"], ["for", "four"], ["no", "know"], ["right", "write"], ["see", "sea"],
        ["by", "buy", "bye"], ["there", "their", "they're"], ["one", "won"], ["eight", "ate"],
        ["hear", "here"], ["be", "bee"], ["i", "eye"], ["new", "knew"], ["night", "knight"],
        ["red", "read"], ["blue", "blew"], ["son", "sun"], ["meet", "meat"], ["week", "weak"],
        ["flower", "flour"], ["tail", "tale"], ["pair", "pear"], ["dear", "deer"], ["hole", "whole"],
        ["road", "rode"], ["wear", "where"], ["our", "hour"], ["its", "it's"], ["your", "you're"]
    ]

    private static let sameWord: [String: Set<String>] = {
        var index: [String: Set<String>] = [:]
        for group in groups {
            for word in group { index[word, default: []].formUnion(group) }
        }
        return index
    }()

    private static let contractions: [String: [String]] = [
        "i'm": ["i", "am"], "it's": ["it", "is"], "we're": ["we", "are"], "you're": ["you", "are"],
        "they're": ["they", "are"], "he's": ["he", "is"], "she's": ["she", "is"], "that's": ["that", "is"],
        "let's": ["let", "us"], "i'll": ["i", "will"], "we'll": ["we", "will"], "you'll": ["you", "will"],
        "i've": ["i", "have"], "we've": ["we", "have"], "don't": ["do", "not"], "can't": ["can", "not"],
        "cannot": ["can", "not"], "isn't": ["is", "not"], "aren't": ["are", "not"], "won't": ["will", "not"],
        "didn't": ["did", "not"], "doesn't": ["does", "not"], "wasn't": ["was", "not"], "what's": ["what", "is"]
    ]
}
