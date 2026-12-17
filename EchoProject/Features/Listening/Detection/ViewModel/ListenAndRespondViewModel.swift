// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Runs Detection: plays each item's sound (or silence), records the child's answer and reveals the result.
@Observable
@MainActor
final class ListenAndRespondViewModel {
    enum Phase {
        case ready
        case playing
        case asking
        case reveal
    }

    private(set) var phase: Phase = .ready
    private(set) var roundIndex = 0
    private(set) var lastAnswerCorrect = false
    private var correctCount = 0

    private var playbackId = 0

    private let exerciseId: String
    private let items: [ExerciseItem]
    let story: DetectionStory
    private let audio: any AudioPlaybackService
    private let progress: any ProgressRepository
    private let router: AppRouter

    init(
        exerciseId: String,
        content: any ContentRepository,
        audio: any AudioPlaybackService,
        progress: any ProgressRepository,
        router: AppRouter
    ) {
        self.exerciseId = exerciseId
        self.items = content.exercise(id: exerciseId)?.items ?? []
        self.story = DetectionStory.forExercise(exerciseId)
        self.audio = audio
        self.progress = progress
        self.router = router
    }

    var title: String {
        switch phase {
        case .ready, .playing: return "Listen to the sound!"
        case .asking: return currentItem?.prompt ?? "Did you hear it?"
        case .reveal:
            guard hasSound else { return story.silentTitle }
            return currentReveal?.title ?? "Hello, \(soundName)!"
        }
    }

    var subtitle: String? {
        guard phase == .reveal else { return nil }
        guard hasSound else { return story.silentSubtitle }
        return currentReveal?.subtitle ?? "I was hiding behind the bush."
    }

    var bubbleTitle: String? {
        switch phase {
        case .ready: return roundIndex == 0 ? story.readyLine : story.nextReadyLine
        case .playing: return story.playingLine
        case .asking: return nil
        case .reveal: return lastAnswerCorrect ? "Nice listening!" : "Almost there!"
        }
    }

    var bubbleDetail: String? {
        switch phase {
        case .ready: return roundIndex == 0 ? "Tap Play to hear the sound." : "Tap Play to hear it."
        case .reveal:
            if lastAnswerCorrect {
                return isLastRound ? story.finishedLine : story.nextLine
            }
            let what = hasSound ? "That was the \(soundName)." : "There was no sound this time."
            return isLastRound
                ? "\(what) You’re learning with every try!"
                : "\(what) Let’s try the next sound."
        default: return nil
        }
    }

    var revealImage: String? {
        guard story.hidingSpot == .bush, phase == .reveal, hasSound else { return nil }
        guard !lastAnswerCorrect else { return currentItem?.image }

        switch currentItem?.text?.lowercased() {
        case "cat": return "img_cat_worried"
        case "dog": return "img_dog_worried"
        default: return currentItem?.image
        }
    }

    var houseImage: String {
        guard phase == .reveal, hasSound, let image = currentReveal?.houseImage else { return "img_house" }
        return image
    }

    var roundText: String {
        "\(roundIndex + 1) of \(items.count)"
    }

    // Plays or stops the sound; when it ends the child is asked whether they heard it.
    func playTapped() {
        if phase == .ready {
            phase = .playing
            playbackId += 1
            let id = playbackId
            Task { await playCurrentSound(id: id) }
        } else if phase == .playing {
            audio.stop()
            phase = .ready
        }
    }

    // Scores the answer against whether the item really had a sound, then shows the reveal.
    func answer(heardIt: Bool) {
        guard phase == .asking else { return }
        lastAnswerCorrect = (heardIt == hasSound)
        if lastAnswerCorrect { correctCount += 1 }
        phase = .reveal
    }

    // Next item, or save the score and open the completion screen after the last one.
    func nextTapped() {
        guard phase == .reveal else { return }
        if isLastRound {
            let outcome = progress.finish(exerciseId: exerciseId, correct: correctCount, total: items.count)
            router.go(.completion(exerciseId: exerciseId, outcome: outcome))
        } else {
            roundIndex += 1
            phase = .ready
        }
    }

    // Back stops the sound and shows the leave overlay.
    func backTapped() {
        audio.stop()
        if phase == .playing { phase = .ready }
        router.presentLeavePractice()
    }

    func stopAll() {
        audio.stop()
    }

    private var currentItem: ExerciseItem? {
        items.indices.contains(roundIndex) ? items[roundIndex] : nil
    }

    private var hasSound: Bool { currentItem?.audio != nil }
    private var isLastRound: Bool { roundIndex >= items.count - 1 }

    private var currentReveal: DetectionStory.Reveal? {
        currentItem?.audio.flatMap { story.reveals[$0] }
    }

    private var soundName: String {
        if let text = currentItem?.text { return text }
        if let name = currentReveal?.name { return name }
        return (currentItem?.image ?? "friend").replacingOccurrences(of: "img_", with: "")
    }

    private func playCurrentSound(id: Int) async {
        if let clip = currentItem?.audio {
            await audio.play(clip)
        } else {
            try? await Task.sleep(for: .seconds(2))
        }
        if id == playbackId && phase == .playing {
            phase = .asking
        }
    }
}
