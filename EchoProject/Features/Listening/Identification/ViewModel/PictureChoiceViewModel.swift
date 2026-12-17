// Foundation: Apple's base library of common types and utilities.
import Foundation
// CoreGraphics: for CGRect.
import CoreGraphics
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Runs Identification: shows the learn-the-sounds step first, then plays each sound and checks the tapped picture.
@Observable
@MainActor
final class PictureChoiceViewModel {
    enum Phase: Equatable {
        case ready
        case playing(replay: Bool)
        case choosing
        case wrong(optionId: String)
        case correct
    }

    struct Picture: Identifiable {
        enum Highlight { case none, correct, wrong }
        let id: String
        let label: String
        let art: String?
        let artFrame: CGRect
        let ground: IdentificationScene.Ground
        let highlight: Highlight
        let canTap: Bool
    }

    enum AudioControl { case play, listening, replay }

    enum HelperTone { case normal, wrong, correct }

    private(set) var phase: Phase = .ready
    private(set) var roundIndex = 0
    private(set) var learning: LearnSoundsViewModel?

    private let exerciseId: String
    private let items: [ExerciseItem]
    private let audio: any AudioPlaybackService
    private let progress: any ProgressRepository
    private let router: AppRouter

    private var firstTryCorrect = 0
    private var missedThisRound = false
    private var playbackId = 0
    private var advanceId = 0

    init(
        exerciseId: String,
        content: any ContentRepository,
        audio: any AudioPlaybackService,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        self.exerciseId = exerciseId
        self.items = content.exercise(id: exerciseId)?.items ?? []
        self.audio = audio
        self.progress = progress
        self.router = router

        let firstOptions = items.first?.options ?? []
        let scene = IdentificationScene.forExercise(exerciseId, optionIds: firstOptions.map(\.id))
        if scene.teachesSounds {
            learning = LearnSoundsViewModel(
                options: firstOptions,
                scene: scene,
                audio: audio,
                router: router,
                onFinished: { [weak self] in self?.learning = nil }
            )
        }
    }

    var progressText: String {
        "Question \(roundIndex + 1) of \(max(items.count, 1))"
    }

    var title: String {
        switch phase {
        case .ready, .playing(replay: false):
            return "Tap play to hear the \(scene.noun)"
        default:
            return currentItem?.prompt ?? "Which \(scene.noun) did you hear?"
        }
    }

    var helper: String {
        switch phase {
        case .ready: return "Listen carefully, then pick the one you heard."
        case .playing: return "Listening…"
        case .choosing: return "Tap the \(scene.noun) you heard."
        case .wrong: return "Not quite — try again!"
        case .correct: return "That’s right! Great listening."
        }
    }

    var helperTone: HelperTone {
        switch phase {
        case .wrong: return .wrong
        case .correct: return .correct
        default: return .normal
        }
    }

    var audioControl: AudioControl {
        switch phase {
        case .ready: return .play
        case .playing: return .listening
        case .choosing, .wrong, .correct: return .replay
        }
    }

    var canPlay: Bool {
        switch phase {
        case .ready, .choosing, .wrong: return true
        default: return false
        }
    }

    var pictures: [Picture] {
        options.compactMap { option in
            guard let slot = scene.slots[option.id] else { return nil }
            let highlight: Picture.Highlight
            switch phase {
            case .wrong(let picked) where picked == option.id: highlight = .wrong
            case .correct where option.id == answerId: highlight = .correct
            default: highlight = .none
            }
            return Picture(
                id: option.id,
                label: option.label,
                art: slot.art,
                artFrame: slot.artFrame,
                ground: slot.ground,
                highlight: highlight,
                canTap: canChoose && phase != .wrong(optionId: option.id)
            )
        }
    }

    func playTapped() {
        guard canPlay else { return }
        playbackId += 1
        let id = playbackId
        phase = .playing(replay: phase != .ready)
        Task { await playSound(id: id) }
    }

    // Right picture celebrates and moves on; a wrong one is marked so the child can try again.
    func pictureTapped(_ optionId: String) {
        guard canChoose, phase != .wrong(optionId: optionId) else { return }
        if optionId == answerId {
            if !missedThisRound { firstTryCorrect += 1 }
            phase = .correct
            moveOnAfterCelebrating()
        } else {
            missedThisRound = true
            phase = .wrong(optionId: optionId)
        }
    }

    func backTapped() {
        stopSound()
        router.presentLeavePractice()
    }

    func stopAll() {
        advanceId += 1
        stopSound()
        learning?.stopAll()
    }

    private var currentItem: ExerciseItem? {
        items.indices.contains(roundIndex) ? items[roundIndex] : nil
    }

    private var options: [Option] { currentItem?.options ?? [] }
    private var answerId: String { currentItem?.correctOptionId ?? "" }

    private var scene: IdentificationScene {
        IdentificationScene.forExercise(exerciseId, optionIds: options.map(\.id))
    }

    private var canChoose: Bool {
        switch phase {
        case .choosing, .wrong: return true
        default: return false
        }
    }

    private func stopSound() {
        playbackId += 1
        audio.stop()
        if case .playing(let replay) = phase {
            phase = replay ? .choosing : .ready
        }
    }

    private func playSound(id: Int) async {
        if let clip = currentItem?.audio {
            await audio.play(clip)
        } else {
            try? await Task.sleep(for: .seconds(2))
        }
        guard id == playbackId, case .playing = phase else { return }
        phase = .choosing
    }

    // After a short celebration: next sound, or save the score and open the completion screen.
    private func moveOnAfterCelebrating() {
        advanceId += 1
        let id = advanceId
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            guard id == advanceId, phase == .correct else { return }
            if roundIndex >= items.count - 1 {
                let outcome = progress.finish(exerciseId: exerciseId, correct: firstTryCorrect, total: items.count)
                router.go(.completion(exerciseId: exerciseId, outcome: outcome))
            } else {
                roundIndex += 1
                missedThisRound = false
                phase = .ready
            }
        }
    }
}
