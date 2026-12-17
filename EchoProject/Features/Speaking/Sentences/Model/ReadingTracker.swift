// Foundation: Apple's base library of common types and utilities.
import Foundation

// Lines up the heard words with the passage; drives both the live highlighting and the final score.
struct ReadingTracker {
    static let lookAhead = 3

    private enum Cost {
        static let wrongWord = 10
        static let skippedWord = 10
        static let extraWord = 15
        static let repeatedWord = 2
        static let filler = 0
        static let joinedOrSplit = 1
    }

    let words: [String]

    private(set) var position = 0
    private(set) var matched: Set<Int> = []
    private(set) var isHearingCurrentWord = false

    init(words: [String]) {
        self.words = words
        position = words.firstIndex { !$0.isEmpty } ?? words.count
    }

    var isFinished: Bool { position >= words.count }

    var expectedCount: Int { words.filter { !$0.isEmpty }.count }

    var correctCount: Int { matched.count }

    var remainingCount: Int {
        words[min(position, words.count)...].filter { !$0.isEmpty }.count
    }

    var isLastWordCorrect: Bool {
        guard let last = words.lastIndex(where: { !$0.isEmpty }) else { return true }
        return matched.contains(last)
    }

    var incorrect: Set<Int> {
        Set((0..<min(position, words.count)).filter { !words[$0].isEmpty && !matched.contains($0) })
    }

    mutating func align(heard: [HeardWord], settled: Bool = true) {
        let result = Self.alignment(words, heard: heard, settled: settled)
        guard result.position > position
                || (result.position == position && result.matched.count >= matched.count) else { return }
        position = result.position
        matched = result.matched
        isHearingCurrentWord = result.isHearingCurrentWord
    }

    mutating func align(heard text: String, settled: Bool = true) {
        align(heard: HeardWord.words(in: text), settled: settled)
    }

    struct Alignment: Equatable {
        var position: Int
        var matched: Set<Int>
        var isHearingCurrentWord: Bool
    }

    static func aligned(_ words: [String], heard: [HeardWord]) -> (position: Int, matched: Set<Int>) {
        let result = alignment(words, heard: heard, settled: true)
        return (result.position, result.matched)
    }

    private enum Step { case match, wrong, skip, joined, split, repeated, extra }

    private struct Score: Comparable {
        var cost: Int
        var missing: Int
        static func < (a: Score, b: Score) -> Bool { (a.cost, a.missing) < (b.cost, b.missing) }
    }

    // Edit-distance alignment that finds the cheapest explanation of what was said (match, wrong, skipped, repeated).
    static func alignment(_ words: [String], heard: [HeardWord], settled: Bool) -> Alignment {
        let expected = words.indices.filter { !words[$0].isEmpty }
        let m = expected.count, n = heard.count

        func word(_ j: Int) -> String { words[expected[j]] }
        func isMatch(_ i: Int, _ j: Int) -> Bool { SpokenWordMatcher.matches(heard[i], word(j)) }

        func extraCost(_ i: Int, before j: Int) -> (cost: Int, step: Step) {
            if SpokenWordMatcher.isFiller(heard[i]) { return (Cost.filler, .extra) }
            if (max(0, j - lookAhead)..<j).contains(where: { isMatch(i, $0) }) { return (Cost.repeatedWord, .repeated) }
            return (Cost.extraWord, .extra)
        }

        let worst = Score(cost: .max / 4, missing: 0)
        var score = Array(repeating: Array(repeating: worst, count: m + 1), count: n + 1)
        var step = Array(repeating: Array(repeating: Step.match, count: m + 1), count: n + 1)
        score[0][0] = Score(cost: 0, missing: 0)

        for i in 0...n {
            for j in 0...m where i > 0 || j > 0 {
                var best = worst, bestStep = Step.match
                func consider(_ from: Score, cost: Int, correct: Int, _ kind: Step) {
                    let candidate = Score(cost: from.cost + cost, missing: from.missing - correct)
                    if candidate < best { best = candidate; bestStep = kind }
                }
                if i > 0, j > 0 {
                    if isMatch(i - 1, j - 1) {
                        consider(score[i - 1][j - 1], cost: 0, correct: 1, .match)
                    } else {
                        consider(score[i - 1][j - 1], cost: Cost.wrongWord, correct: 0, .wrong)
                    }
                }
                if i > 0, j > 1, SpokenWordMatcher.joinedWord(heard[i - 1], matches: word(j - 2), word(j - 1)) {
                    consider(score[i - 1][j - 2], cost: Cost.joinedOrSplit, correct: 2, .joined)
                }
                if i > 1, j > 0, SpokenWordMatcher.splitWords(heard[i - 2], heard[i - 1], match: word(j - 1)) {
                    consider(score[i - 2][j - 1], cost: Cost.joinedOrSplit, correct: 1, .split)
                }
                let extra = i > 0 ? extraCost(i - 1, before: j) : nil
                if let extra, extra.step == .repeated {
                    consider(score[i - 1][j], cost: extra.cost, correct: 0, .repeated)
                }
                if j > 0 {
                    consider(score[i][j - 1], cost: Cost.skippedWord, correct: 0, .skip)
                }
                if let extra, extra.step == .extra {
                    consider(score[i - 1][j], cost: extra.cost, correct: 0, .extra)
                }
                score[i][j] = best
                step[i][j] = bestStep
            }
        }

        var j = (0...m).min { (score[n][$0], $0) < (score[n][$1], $1) } ?? 0
        var reached = j

        var steps: [(kind: Step, heard: Int, word: Int)] = []
        var i = n
        while i > 0 || j > 0 {
            let kind = step[i][j]
            switch kind {
            case .match, .wrong:
                steps.append((kind, i - 1, j - 1)); i -= 1; j -= 1
            case .joined:
                steps.append((kind, i - 1, j - 1)); i -= 1; j -= 2
            case .split:
                steps.append((kind, i - 1, j - 1)); i -= 2; j -= 1
            case .skip:
                steps.append((kind, -1, j - 1)); j -= 1
            case .repeated, .extra:
                steps.append((kind, i - 1, j)); i -= 1
            }
        }
        steps.reverse()

        var isHearingCurrentWord = false
        if !settled, let last = steps.last, last.kind == .wrong, last.heard == n - 1,
           SpokenWordMatcher.mayBeStartOf(heard[n - 1], word(last.word)) {
            steps.removeLast()
            reached = last.word
            isHearingCurrentWord = true
        }

        var matched: Set<Int> = []
        for (kind, heardIndex, wordIndex) in steps {
            switch kind {
            case .match, .split:
                matched.insert(expected[wordIndex])
            case .joined:
                matched.insert(expected[wordIndex - 1])
                matched.insert(expected[wordIndex])
            case .repeated:
                let recent = max(0, wordIndex - lookAhead)..<wordIndex
                if let fix = recent.reversed().first(where: { !matched.contains(expected[$0]) && isMatch(heardIndex, $0) }) {
                    matched.insert(expected[fix])
                }
            case .wrong, .skip, .extra:
                break
            }
        }

        let position = reached < m ? expected[reached] : words.count
        return Alignment(position: position, matched: matched, isHearingCurrentWord: isHearingCurrentWord)
    }
}
