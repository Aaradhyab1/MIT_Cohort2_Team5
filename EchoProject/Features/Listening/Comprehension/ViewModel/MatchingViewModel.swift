// Foundation: for TimeInterval.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Matching question: the child draws lines from each character to what it did, checks, and retries until correct.
@Observable
@MainActor
final class MatchingViewModel {

    enum State: Equatable {
        case answering
        case correct
        case incorrect
    }

    enum Mark: Equatable {
        case correct
        case incorrect
    }

    struct Tile: Identifiable, Hashable {
        let id: String
        let label: String
        let image: String?
    }

    struct Row: Identifiable, Hashable {
        let id: Int
        let left: Tile
        let right: Tile
    }

    enum Side: Hashable {
        case left
        case right
    }

    struct Endpoint: Hashable {
        let side: Side
        let tileId: String
    }

    struct Connection: Identifiable, Hashable {
        let leftId: String
        let rightId: String
        var id: String { leftId }
    }

    let prompt: String
    let instruction: String
    let rows: [Row]
    private(set) var state: State = .answering
    private(set) var matches: [String: String] = [:]
    private(set) var dragOrigin: Endpoint?
    private(set) var dragTarget: Endpoint?
    private(set) var connectionRevision = 0

    private(set) var isShowingTutorial = false
    private(set) var tutorialStep: ComprehensionTutorial.MatchingStep = .waiting
    private(set) var tutorialTransition: (duration: TimeInterval, curve: ComprehensionTutorial.Curve) =
        (ComprehensionTutorial.animationDuration, .easeInOut)
    private(set) var tutorialPlaybackID = 0

    private var attempts = 0
    private let onFinished: (_ correctFirstTime: Bool) -> Void

    // Characters come from the question item and actions from the answers item; matching pairs share the same id.
    init(question: ExerciseItem, answers: ExerciseItem, onFinished: @escaping (_ correctFirstTime: Bool) -> Void) {
        prompt = question.prompt ?? ""
        instruction = question.text ?? ""
        let left = (question.options ?? []).map { Tile(id: $0.id, label: $0.label, image: $0.image) }
        let right = (answers.options ?? []).map { Tile(id: $0.id, label: $0.label, image: $0.image) }
        rows = zip(left, right).enumerated().map { index, pair in
            Row(id: index, left: pair.0, right: pair.1)
        }
        self.onFinished = onFinished
    }

    var subtitle: String {
        switch state {
        case .answering: instruction
        case .correct: "All matches are correct!"
        case .incorrect: "Not quite yet. Try the pairs again."
        }
    }

    var canCheck: Bool {
        state == .answering && matches.count == rows.count
    }

    var connections: [Connection] {
        rows.compactMap { row in
            matches[row.left.id].map { Connection(leftId: row.left.id, rightId: $0) }
        }
    }

    var isConnecting: Bool { dragOrigin != nil }

    // Card and line states the View reads: connected, highlighted, and the result mark after Check.
    func isConnected(_ endpoint: Endpoint) -> Bool {
        partner(of: endpoint) != nil
    }

    func isHighlighted(_ endpoint: Endpoint) -> Bool {
        endpoint == dragOrigin || endpoint == dragTarget
    }

    func mark(for connection: Connection) -> Mark? {
        guard state != .answering else { return nil }
        return connection.leftId == connection.rightId ? .correct : .incorrect
    }

    func mark(for endpoint: Endpoint) -> Mark? {
        guard let partner = partner(of: endpoint) else { return nil }
        let connection = endpoint.side == .left
            ? Connection(leftId: endpoint.tileId, rightId: partner)
            : Connection(leftId: partner, rightId: endpoint.tileId)
        return mark(for: connection)
    }

    func tile(for endpoint: Endpoint) -> Tile? {
        rows.lazy.map { endpoint.side == .left ? $0.left : $0.right }.first { $0.id == endpoint.tileId }
    }

    func candidates(for endpoint: Endpoint) -> [Endpoint] {
        rows.map { row in
            endpoint.side == .left
                ? Endpoint(side: .right, tileId: row.right.id)
                : Endpoint(side: .left, tileId: row.left.id)
        }
    }

    func connectedTile(for endpoint: Endpoint) -> Tile? {
        guard let partner = partner(of: endpoint) else { return nil }
        return tile(for: Endpoint(side: endpoint.side == .left ? .right : .left, tileId: partner))
    }

    var tutorialHasStarted: Bool { tutorialStep.hasStarted }
    var tutorialIsComplete: Bool { tutorialStep.isCompleted }
    var tutorialCanSkip: Bool { !tutorialIsComplete }
    var tutorialShowsHand: Bool { tutorialStep.showsHand }
    var tutorialHandSpot: ComprehensionTutorial.MatchingHandSpot { tutorialStep.handSpot }
    var tutorialHandIsPressing: Bool { tutorialStep.handIsPressing }
    var tutorialIsChecked: Bool { tutorialIsComplete }

    // Tutorial frames shown on screen while the How to play demo runs.
    func tutorialLineProgress(forPair index: Int) -> Double {
        tutorialStep.lineProgress(forPair: index)
    }

    func tutorialPairIsConnected(at index: Int) -> Bool {
        tutorialLineProgress(forPair: index) >= 1
    }

    func tutorialItemIsActive(_ id: String) -> Bool {
        tutorialStep.activeItems.contains(id)
    }

    // Line drawing flow: start on a card, hover a card on the other side, release to connect.
    func didBeginConnecting(from origin: Endpoint) {
        guard state == .answering, !isShowingTutorial, dragOrigin == nil else { return }
        disconnect(origin)
        dragOrigin = origin
        dragTarget = nil
    }

    func didMoveConnection(over target: Endpoint?) {
        guard let origin = dragOrigin else { return }
        if let target, target.side != origin.side {
            dragTarget = target
        } else {
            dragTarget = nil
        }
    }

    func didEndConnecting() {
        defer {
            dragOrigin = nil
            dragTarget = nil
        }
        guard let origin = dragOrigin, let target = dragTarget else { return }
        connect(origin, target)
    }

    func didCancelConnecting() {
        dragOrigin = nil
        dragTarget = nil
    }

    // Connects two cards; a card can only have one line, so an older line on either card is replaced.
    func connect(_ first: Endpoint, _ second: Endpoint) {
        guard state == .answering, first.side != second.side else { return }
        let (leftTileId, rightTileId) = first.side == .left
            ? (first.tileId, second.tileId)
            : (second.tileId, first.tileId)
        if let previousLeft = self.leftId(matchedTo: rightTileId) {
            matches[previousLeft] = nil
        }
        matches[leftTileId] = rightTileId
        connectionRevision += 1
    }

    func disconnect(_ endpoint: Endpoint) {
        guard state == .answering else { return }
        switch endpoint.side {
        case .left:
            matches[endpoint.tileId] = nil
        case .right:
            if let leftTileId = self.leftId(matchedTo: endpoint.tileId) {
                matches[leftTileId] = nil
            }
        }
    }

    // Correct when every character is joined to the action with the same id; counts the attempt.
    func didTapCheck() {
        guard canCheck else { return }
        didCancelConnecting()
        attempts += 1
        state = matches.allSatisfy { $0.key == $0.value } ? .correct : .incorrect
    }

    func didTapTryAgain() {
        matches = [:]
        didCancelConnecting()
        state = .answering
    }

    // Reports back to the story whether it was right on the first try, which finishes the story.
    func didTapContinue() {
        onFinished(attempts == 1)
    }

    // Opens the How to play demo and plays it through its scripted frames.
    func didTapHowToPlay() {
        guard !isShowingTutorial else { return }
        didCancelConnecting()
        tutorialPlaybackID += 1
        tutorialStep = .waiting
        isShowingTutorial = true
    }

    func didTapDismissTutorial() {
        stopTutorialPlayback()
    }

    func didLeaveTutorial() {
        stopTutorialPlayback()
    }

    func playTutorial(reduceMotion: Bool) async {
        guard isShowingTutorial else { return }
        let playbackID = tutorialPlaybackID

        if reduceMotion {
            tutorialStep = .completed
            return
        }

        for (index, transition) in ComprehensionTutorial.matchingTransitions.enumerated() {
            let pause = ComprehensionTutorial.matchingPause(before: index)
            guard await waitForTutorialTransition(after: pause, playbackID: playbackID) else { return }
            tutorialTransition = (transition.duration, transition.curve)
            tutorialStep = transition.step
        }
    }

    private func stopTutorialPlayback() {
        guard isShowingTutorial else { return }
        isShowingTutorial = false
        tutorialPlaybackID += 1
        tutorialStep = .waiting
    }

    private func waitForTutorialTransition(after delay: TimeInterval, playbackID: Int) async -> Bool {
        do {
            try await Task.sleep(for: .seconds(delay))
        } catch {
            return false
        }

        return !Task.isCancelled && isShowingTutorial && tutorialPlaybackID == playbackID
    }

    private func partner(of endpoint: Endpoint) -> String? {
        switch endpoint.side {
        case .left: matches[endpoint.tileId]
        case .right: leftId(matchedTo: endpoint.tileId)
        }
    }

    private func leftId(matchedTo rightId: String) -> String? {
        matches.first { $0.value == rightId }?.key
    }
}
