// Foundation: for TimeInterval.
import Foundation

// Result of checking one vowel try.
nonisolated struct VowelCheck: Hashable {
    let isMatch: Bool
    let heard: String?
    let matchingSeconds: TimeInterval
}

// Checks whether a recording contains the expected vowel (Sounds).
@MainActor
protocol VowelCheckService: AnyObject {
    func check(_ recording: RecordingResult, expecting ipa: String) async -> VowelCheck
}

// Counts every voiced try as correct, for previews and the demo.
@MainActor
final class DummyVowelCheckService: VowelCheckService {
    var answer = true

    func check(_ recording: RecordingResult, expecting ipa: String) async -> VowelCheck {
        VowelCheck(isMatch: answer, heard: answer ? VowelFormants.family(of: ipa) : nil,
                   matchingSeconds: answer ? recording.duration : 0)
    }
}
