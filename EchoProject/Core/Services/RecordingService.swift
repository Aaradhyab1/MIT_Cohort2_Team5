// Foundation: for Date and TimeInterval.
import Foundation

// Which outcome the dummy recorder acts out, so demos can show every recording state.
enum RecordingScenario: String, CaseIterable, Identifiable {
    case normal
    case micDenied
    case noVoice

    var id: String { rawValue }
}

// Raw facts about a recording; ViewModels decide what they mean.
struct RecordingResult: Hashable {
    let fileName: String?
    let duration: TimeInterval
    let peakLevel: Double
}

// Records the child through the microphone and plays the recording back.
@MainActor
protocol RecordingService: AnyObject {
    var isRecording: Bool { get }
    var currentLevel: Double { get }
    func requestPermission() async -> Bool
    func startRecording()
    func stopRecording() -> RecordingResult
    func playRecording(_ result: RecordingResult) async
}

// Fake recorder for previews, tests and demos.
@MainActor
final class DummyRecordingService: RecordingService {
    var scenario: RecordingScenario = .normal

    private(set) var isRecording = false
    let currentLevel = 0.0
    private var startedAt: Date?

    func requestPermission() async -> Bool {
        scenario != .micDenied
    }

    func startRecording() {
        isRecording = true
        startedAt = Date()
    }

    func stopRecording() -> RecordingResult {
        let duration = startedAt.map { Date().timeIntervalSince($0) } ?? 0
        isRecording = false
        startedAt = nil
        return RecordingResult(
            fileName: nil,
            duration: duration,
            peakLevel: scenario == .noVoice ? 0.02 : 0.6
        )
    }

    func playRecording(_ result: RecordingResult) async {
        let seconds = min(max(result.duration, 1), 3)
        try? await Task.sleep(for: .seconds(seconds))
    }
}
