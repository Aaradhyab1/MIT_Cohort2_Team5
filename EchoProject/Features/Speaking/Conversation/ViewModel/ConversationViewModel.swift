// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Runs the role-play: the shopkeeper asks aloud, the child answers by voice, and the answer is checked against the choices.
@Observable
@MainActor
final class ConversationViewModel {
    static let voiceThreshold = 0.01
    static let maxRecordingSeconds = 6
    static let stopDelayAfterAnswer: Duration = .seconds(1)

    let title: String

    private(set) var phase: ConversationPhase = .intro
    private(set) var turnIndex = 0
    private(set) var shopkeeperLine = ""
    private(set) var childLine: String?
    private(set) var notice: String?
    private(set) var heardText = ""
    private(set) var order: [ConversationChoice] = []
    private(set) var needsTapToSpeak = false

    private let exerciseId: String
    private let turns: [ConversationTurn]
    let scene: ConversationScene

    private let recording: any RecordingService
    private let speech: any SpeechRecognitionService
    private let voice: any SpeechSynthesisService
    private let progress: any ProgressRepository
    private let router: AppRouter

    private var hadRetry = false
    private var silentTries = 0
    static let maxSilentTries = 2
    private var firstTryCount = 0
    private var task: Task<Void, Never>?
    private var autoStopTask: Task<Void, Never>?

    // Turns come from the exercise's items in the content repository; the scene comes from the exercise id.
    init(
        exerciseId: String,
        content: any ContentRepository,
        recording: any RecordingService,
        speech: any SpeechRecognitionService,
        voice: any SpeechSynthesisService,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        let exercise = content.exercise(id: exerciseId)
        self.exerciseId = exerciseId
        self.title = exercise?.title ?? "Conversation"
        self.turns = (exercise?.items ?? []).map(ConversationTurn.init)
        self.scene = ConversationScene.forExercise(exerciseId)
        self.recording = recording
        self.speech = speech
        self.voice = voice
        self.progress = progress
        self.router = router
    }

    private var currentTurn: ConversationTurn? {
        turns.indices.contains(turnIndex) ? turns[turnIndex] : nil
    }

    var turnCount: Int { turns.count }

    var turnText: String { "Turn \(min(turnIndex, turns.count - 1) + 1) of \(turns.count)" }

    var choices: [ConversationChoice] { currentTurn?.choices ?? [] }

    var prompt: String { currentTurn?.prompt ?? "" }

    var backgroundImageName: String? {
        (currentTurn ?? turns.last)?.imageName ?? scene.turnBackground
    }

    var finishedPictureName: String? {
        scene.showsOrderPicture ? iceCreamImageName : nil
    }

    var listenText: String { "Listen to \(scene.partner)…" }

    var iceCreamImageName: String {
        (["img_icecream"] + order.map { $0.label.lowercased() }).joined(separator: "_")
    }

    var orderSummary: String {
        let words = order.map { $0.label.lowercased() }
        guard let last = words.last else { return "" }
        let rest = words.dropLast()
        return rest.isEmpty ? last : rest.joined(separator: ", ") + " and " + last
    }

    // Start: makes sure on-device speech recognition is ready, then asks the first question.
    func didTapStart() {
        guard phase == .intro else { return }
        phase = .preparing
        task?.cancel()
        task = Task {
            guard await speech.prepare() else {
                phase = .unavailable
                return
            }
            askCurrentQuestion(after: nil)
        }
    }

    private func askCurrentQuestion(after lead: String?) {
        guard let currentTurn else { return }
        hadRetry = false
        silentTries = 0
        notice = nil
        heardText = ""
        say([lead, currentTurn.question].compactMap { $0 }.joined(separator: " "), then: .yourTurn)
    }

    // Shopkeeper speaks a line with the shared voice, then moves to the next phase (recording starts automatically).
    private func say(_ line: String, then next: ConversationPhase) {
        task?.cancel()
        voice.stop()
        shopkeeperLine = line
        phase = .shopkeeperTalking
        task = Task {
            await voice.speak(line, slowly: false)
            guard !Task.isCancelled, phase == .shopkeeperTalking else { return }
            if next == .finished {
                finish()
            } else {
                phase = next
                if next == .yourTurn { startRecording() }
            }
        }
    }

    func didTapHearAgain() {
        guard phase == .yourTurn else { return }
        notice = nil
        say(shopkeeperLine, then: .yourTurn)
    }

    func didTapSpeak() {
        silentTries = 0
        startRecording()
    }

    // Asks for mic and speech permission, records, and listens live; stops on its own after a time limit.
    private func startRecording() {
        guard phase == .yourTurn else { return }
        needsTapToSpeak = false
        task?.cancel()
        voice.stop()
        notice = nil
        task = Task {
            let micAllowed = await recording.requestPermission()
            let speechAllowed = await speech.requestPermission()
            guard micAllowed, speechAllowed else {
                phase = .micDenied
                return
            }
            heardText = ""
            recording.startRecording()
            guard recording.isRecording else {
                notice = "The microphone didn't start. Please try again."
                phase = .yourTurn
                return
            }
            phase = .recording
            speech.startListening(expecting: choices.map { $0.label.lowercased() }) { [weak self] text in
                self?.heardWhileRecording(text)
            }

            try? await Task.sleep(for: .seconds(Self.maxRecordingSeconds))
            if !Task.isCancelled { await finishRecording() }
        }
    }

    // As soon as one of the choices is heard live, recording stops shortly after.
    private func heardWhileRecording(_ text: String) {
        guard phase == .recording, autoStopTask == nil,
              ChoiceMatcher.choice(in: text, from: choices) != nil else { return }
        autoStopTask = Task {
            try? await Task.sleep(for: Self.stopDelayAfterAnswer)
            guard !Task.isCancelled, phase == .recording else { return }
            didTapStop()
        }
    }

    func didTapStop() {
        autoStopTask?.cancel()
        autoStopTask = nil
        task?.cancel()
        task = Task { await finishRecording() }
    }

    // Silence asks again; otherwise transcribe, match a choice, confirm it and ask the next question or finish.
    private func finishRecording() async {
        guard phase == .recording else { return }
        speech.stopListening()
        autoStopTask?.cancel()
        autoStopTask = nil
        let result = recording.stopRecording()

        guard result.peakLevel >= Self.voiceThreshold else {
            silentTries += 1
            if silentTries < Self.maxSilentTries {
                say("I didn't hear you. " + (currentTurn?.question ?? ""), then: .yourTurn)
            } else {
                notice = "I didn't hear that. Tap to speak when you're ready."
                needsTapToSpeak = true
                phase = .yourTurn
            }
            return
        }

        phase = .checking
        heardText = await speech.transcribe(result, expecting: choices.map { $0.label.lowercased() })

        guard let turn = currentTurn, let choice = ChoiceMatcher.choice(in: heardText, from: choices) else {
            hadRetry = true
            notice = heardText.isEmpty ? nil : "We heard: “\(heardText)”"
            say(currentTurn?.retryLine ?? "", then: .yourTurn)
            return
        }

        childLine = choice.label
        order.append(choice)
        if !hadRetry { firstTryCount += 1 }
        let confirmation = turn.confirmation(for: choice)
        turnIndex += 1
        if currentTurn == nil {
            say(confirmation + " " + scene.spokenEnding, then: .finished)
        } else {
            askCurrentQuestion(after: confirmation)
        }
    }

    // Done on the end screen returns to the Speaking home.
    func didTapDone() {
        stopAll()
        router.popToRoot()
    }

    // Back leaves directly before or after the chat, and shows the leave overlay in the middle of it.
    func didTapBack() {
        switch phase {
        case .intro, .finished, .unavailable, .micDenied:
            stopAll()
            router.back()
        default:
            router.presentLeavePractice()
        }
    }

    func stopAll() {
        task?.cancel()
        autoStopTask?.cancel()
        autoStopTask = nil
        speech.stopListening()
        voice.stop()
        if recording.isRecording { _ = recording.stopRecording() }
    }

    // Saves answers right on the first try as the score in the progress repository.
    private func finish() {
        _ = progress.finish(exerciseId: exerciseId, correct: firstTryCount, total: turns.count)
        phase = .finished
    }
}
