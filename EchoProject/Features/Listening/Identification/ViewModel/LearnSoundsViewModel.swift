// Foundation: Apple's base library of common types and utilities.
import Foundation
// CoreGraphics: for CGPoint and CGRect.
import CoreGraphics
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Plays each picture's sound once automatically, lets the child replay them, then hands over to the game.
@Observable
@MainActor
final class LearnSoundsViewModel {
    struct Item: Identifiable {
        enum State { case new, playing, heard }
        let id: String
        let label: String
        let art: String?
        let artFrame: CGRect
        let ground: IdentificationScene.Ground
        let labelCenter: CGPoint
        let state: State
    }

    private(set) var heard: Set<String> = []
    private(set) var playingId: String?
    private(set) var isAutoPlaying = false
    private var hasAutoPlayed = false

    private let options: [Option]
    private let scene: IdentificationScene
    private let audio: any AudioPlaybackService
    private let router: AppRouter
    private let onFinished: () -> Void
    private var playbackId = 0

    init(
        options: [Option],
        scene: IdentificationScene,
        audio: any AudioPlaybackService,
        router: AppRouter,
        onFinished: @escaping () -> Void
    ) {
        self.options = options
        self.scene = scene
        self.audio = audio
        self.router = router
        self.onFinished = onFinished
    }

    var headerText: String { "Learn the sounds" }

    var title: String {
        if let name = playingName { return "This is the \(name.lowercased())" }
        if allHeard { return "You heard them all!" }
        return "Meet the \(scene.noun)s"
    }

    var helper: String {
        if playingId != nil { return "Listen to how it sounds…" }
        if allHeard { return "Tap an instrument to hear its sound again." }
        if isAutoPlaying { return "Listen to each \(scene.noun)…" }
        return "Tap each \(scene.noun) to hear its sound."
    }

    var heardCount: Int { heard.count }
    var total: Int { options.count }

    var progressCaption: String {
        allHeard ? "All \(total) heard" : "\(heardCount) of \(total) heard"
    }

    var showsStart: Bool { allHeard && playingId == nil && !isAutoPlaying }

    var items: [Item] {
        options.compactMap { option in
            guard let slot = scene.slots[option.id] else { return nil }
            let state: Item.State
            if playingId == option.id {
                state = .playing
            } else if heard.contains(option.id) {
                state = .heard
            } else {
                state = .new
            }
            return Item(id: option.id, label: option.label, art: slot.art,
                        artFrame: slot.artFrame, ground: slot.ground,
                        labelCenter: slot.labelCenter, state: state)
        }
    }

    func startAutoPlay() {
        guard !hasAutoPlayed else { return }
        hasAutoPlayed = true
        playbackId += 1
        let id = playbackId
        isAutoPlaying = true
        Task {
            try? await Task.sleep(for: .seconds(0.8))
            for option in options {
                guard id == playbackId else { return }
                playingId = option.id
                heard.insert(option.id)
                await play(option)
                guard id == playbackId else { return }
                playingId = nil
                try? await Task.sleep(for: .seconds(0.6))
            }
            try? await Task.sleep(for: .seconds(1.5))
            guard id == playbackId else { return }
            isAutoPlaying = false
        }
    }

    func itemTapped(_ optionId: String) {
        guard let option = options.first(where: { $0.id == optionId }) else { return }
        playbackId += 1
        let id = playbackId
        isAutoPlaying = false
        playingId = optionId
        heard.insert(optionId)
        Task {
            await play(option)
            guard id == playbackId else { return }
            playingId = nil
        }
    }

    func startTapped() {
        stopAll()
        onFinished()
    }

    func backTapped() {
        stopAll()
        router.presentLeavePractice()
    }

    func stopAll() {
        playbackId += 1
        audio.stop()
        playingId = nil
        isAutoPlaying = false
    }

    private var allHeard: Bool { !options.isEmpty && heard.count == options.count }

    private func play(_ option: Option) async {
        if let clip = option.audio {
            await audio.play(clip)
        } else {
            try? await Task.sleep(for: .seconds(2))
        }
    }

    private var playingName: String? {
        options.first { $0.id == playingId }?.label
    }
}
