// Foundation: for TimeInterval.
import Foundation

// What the narrator reports while reading a story.
enum NarrationEvent: Equatable {
    case started
    case progress(Double)
    case paused
    case resumed
    case finished
    case failed(String)
}

// Narration speeds; normal uses the app's standard voice rate.
enum NarrationSpeed: String, CaseIterable, Identifiable {
    case slow
    case normal
    case fast

    var id: Self { self }

    var label: String {
        switch self {
        case .slow: "Slow"
        case .normal: "Normal"
        case .fast: "Fast"
        }
    }

    var symbol: String {
        switch self {
        case .slow: "tortoise.fill"
        case .normal: "figure.walk"
        case .fast: "hare.fill"
        }
    }

    var rate: Float {
        switch self {
        case .slow: EchoVoice.slowRate
        case .normal: EchoVoice.normalRate
        case .fast: 0.48
        }
    }

    var wordsPerMinute: Double {
        switch self {
        case .slow: 120
        case .normal: 140
        case .fast: 160
        }
    }
}

// Reads a story aloud, sentence by sentence, and reports progress through onEvent.
@MainActor
protocol StoryNarrationService: AnyObject {
    var onEvent: ((NarrationEvent) -> Void)? { get set }
    func speak(_ text: String, from fraction: Double, speed: NarrationSpeed)
    func pause()
    func resume()
    func stop()
    func measuredDuration(of text: String, speed: NarrationSpeed) async -> TimeInterval?
}

// Defaults: a word-count estimate of the length, and no measurement unless the narrator supports it.
extension StoryNarrationService {
    func estimatedDuration(of text: String, speed: NarrationSpeed) -> TimeInterval {
        StoryText.estimatedDuration(of: text, speed: speed)
    }

    func measuredDuration(of text: String, speed: NarrationSpeed) async -> TimeInterval? {
        nil
    }
}

// One sentence of a story and where it starts in the text.
struct StorySentence: Equatable {
    let text: String
    let offset: Int
}

// Splits story text into sentences and estimates reading time.
enum StoryText {
    static let pauseAfterSentence: TimeInterval = 0.35

    static func estimatedDuration(of text: String, speed: NarrationSpeed = .normal) -> TimeInterval {
        let words = text.split { $0.isWhitespace }.count
        return Double(words) / speed.wordsPerMinute * 60 + Double(sentences(in: text).count) * pauseAfterSentence
    }

    static func sentences(in text: String) -> [StorySentence] {
        var result: [StorySentence] = []
        text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .bySentences) { sentence, range, _, _ in
            guard let sentence, !sentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            let offset = text.utf16.distance(from: text.utf16.startIndex, to: range.lowerBound)
            result.append(StorySentence(text: sentence, offset: offset))
        }
        return result
    }
}
