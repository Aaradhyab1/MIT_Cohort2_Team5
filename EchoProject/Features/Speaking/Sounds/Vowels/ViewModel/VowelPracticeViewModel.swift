// Foundation: for TimeInterval.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Runs the sound-friend practice: plays each friend's sound, records tries, and moves the friend on good tries.
@Observable
@MainActor
final class VowelPracticeViewModel {
    static let triesPerFriend = 3
    static let voiceThreshold = 0.01
    static let minimumVoiceSeconds: TimeInterval = 0.5
    static let maxRecordingSeconds = 3

    let friends: [SoundFriend]

    private(set) var phase: VowelPracticePhase = .meet
    private(set) var friendIndex = 0
    private(set) var goodTries = 0

    private let exerciseId: String
    private let recording: any RecordingService
    private let vowelCheck: any VowelCheckService
    private let voice: any SpeechSynthesisService
    private let progress: any ProgressRepository
    private let router: AppRouter
    private var totalTries = 0
    private var task: Task<Void, Never>?
    private var isChecking = false

    init(
        exerciseId: String,
        friends: [SoundFriend] = SoundFriend.vowelFriends,
        recording: any RecordingService,
        vowelCheck: any VowelCheckService,
        voice: any SpeechSynthesisService,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        self.exerciseId = exerciseId
        self.friends = friends
        self.recording = recording
        self.vowelCheck = vowelCheck
        self.voice = voice
        self.progress = progress
        self.router = router
    }

    var friend: SoundFriend { friends[min(friendIndex, friends.count - 1)] }

    var isLastFriend: Bool { friendIndex >= friends.count - 1 }

    var positionText: String { "Sound \(friendIndex + 1) of \(friends.count)" }

    // Screen state: path stops, progress along the path, and the title and subtitle for each phase.
    var stops: [PathStop] {
        (0..<(Self.triesPerFriend - 1)).map { index in
            if index < goodTries { return .reached }
            if index == goodTries && phase == .tryAgain { return .tryAgain }
            return .waiting
        }
    }

    var pathProgress: Double { Double(goodTries) / Double(Self.triesPerFriend) }

    var isMicActive: Bool { phase == .listening }

    var title: String {
        switch phase {
        case .meet, .playing: "Meet \(friend.name)"
        case .ready, .listening: readyTitle
        case .tryAgain: "So close!"
        case .reachedGoal: "Hooray!"
        case .micDenied: "Let’s turn on the mic"
        case .finished: "You met\n\(friends.count) sound friends!"
        }
    }

    var subtitle: String {
        switch phase {
        case .meet, .playing: "\(friend.name) says “\(friend.vowel)”."
        case .ready: readySubtitle
        case .listening: "Listening…"
        case .tryAgain: "Try “\(friend.vowel)” again."
        case .reachedGoal: friend.goalLine
        case .micDenied: "Ask a grown-up to allow the microphone in Settings."
        case .finished: "You practised \(vowelList)."
        }
    }

    private var readyTitle: String {
        switch goodTries {
        case 0: "Your turn"
        case Self.triesPerFriend - 1: "Almost home!"
        default: "Nice one!"
        }
    }

    private var readySubtitle: String {
        switch goodTries {
        case 0: "Say “\(friend.vowel)” to reach \(friend.goalName)."
        case Self.triesPerFriend - 1: "One more “\(friend.vowel)”!"
        default: "Say “\(friend.vowel)” again!"
        }
    }

    private var vowelList: String {
        let quoted = friends.map { "“\($0.vowel)”" }
        guard quoted.count > 1 else { return quoted.first ?? "" }
        return quoted.dropLast().joined(separator: ", ") + " and " + (quoted.last ?? "")
    }

    var nextButtonTitle: String { isLastFriend ? "Finish" : "Next sound" }

    // Plays the friend's sound with the shared voice, then waits for the child's turn.
    func didTapPlay() {
        task?.cancel()
        phase = .playing
        task = Task {
            await playFriendSound()
            if phase == .playing { phase = .ready }
        }
    }

    func didTapPause() {
        task?.cancel()
        voice.stop()
        phase = .meet
    }

    func didTapListenAgain() {
        task?.cancel()
        task = Task { await playFriendSound() }
    }

    private func playFriendSound() async {
        if let spoken = friend.spoken {
            await voice.speak(spoken, slowly: true)
        } else if friend.ipa.isEmpty {
            await voice.speak(friend.vowel, slowly: true)
        } else {
            await voice.speakSound(friend.vowel, ipa: friend.ipa)
        }
    }

    // Mic: asks permission, records until tapped again or the time limit, then checks the try.
    func didTapMicrophone() {
        guard !isChecking else { return }
        if phase == .listening {
            task?.cancel()
            task = Task { await finishTry() }
            return
        }
        task?.cancel()
        voice.stop()
        task = Task {
            guard await recording.requestPermission() else {
                phase = .micDenied
                return
            }
            recording.startRecording()
            guard recording.isRecording else {
                phase = .tryAgain
                return
            }
            phase = .listening
            try? await Task.sleep(for: .seconds(Self.maxRecordingSeconds))
            if !Task.isCancelled { await finishTry() }
        }
    }

    // A good try moves the friend a stop and adds a star; a miss only marks the next stop as try again.
    private func finishTry() async {
        guard phase == .listening, !isChecking else { return }
        isChecking = true
        defer { isChecking = false }
        let result = recording.stopRecording()
        totalTries += 1
        guard await isGoodTry(result) else {
            phase = .tryAgain
            return
        }
        goodTries += 1
        phase = goodTries >= Self.triesPerFriend ? .reachedGoal : .ready
    }

    // Good try: loud and long enough, and for vowels the on-device vowel check must also match.
    private func isGoodTry(_ result: RecordingResult) async -> Bool {
        guard result.peakLevel >= Self.voiceThreshold, result.duration >= Self.minimumVoiceSeconds else {
            return false
        }
        guard friend.usesVowelCheck else { return true }
        return await vowelCheck.check(result, expecting: friend.ipa).isMatch
    }

    // Moves to the next friend, or to the finished screen after the last one.
    func didTapNext() {
        if isLastFriend {
            phase = .finished
        } else {
            friendIndex += 1
            goodTries = 0
            phase = .meet
        }
    }

    // Saves the score (good tries out of all tries) and returns to where the practice was started.
    func didTapDone() {
        let goodTotal = friends.count * Self.triesPerFriend
        _ = progress.finish(exerciseId: exerciseId, correct: goodTotal, total: max(totalTries, goodTotal))
        router.leavePractice()
    }

    func didTapBack() {
        router.presentLeavePractice()
    }

    // Stops the voice and any recording when the screen goes away.
    func onDisappear() {
        task?.cancel()
        voice.stop()
        if recording.isRecording { _ = recording.stopRecording() }
    }
}
