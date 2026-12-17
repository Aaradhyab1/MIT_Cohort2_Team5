// Foundation: for TimeInterval.
import Foundation

// Scripted "How to play" demos for Ordering and Matching: the steps, sample cards and timing of each animation.
enum ComprehensionTutorial {
    // Frames of the Ordering demo, played in order: cards appear, a hand drags each one into its numbered place.
    enum OrderingStep: Int, Equatable {
        case waiting
        case pointToSeed
        case seedPlaced
        case pointToWater
        case waterPlaced
        case pointToFlower
        case completed

        var placedCardCount: Int {
            switch self {
            case .waiting, .pointToSeed: 0
            case .seedPlaced, .pointToWater: 1
            case .waterPlaced, .pointToFlower: 2
            case .completed: 3
            }
        }

        var handTarget: String? {
            switch self {
            case .pointToSeed, .seedPlaced: "seed"
            case .pointToWater, .waterPlaced: "water"
            case .pointToFlower: "flower"
            case .waiting, .completed: nil
            }
        }

        var isCompleted: Bool { self == .completed }
        var hasStarted: Bool { self != .waiting }
    }

    // Frames of the Matching demo: press a fruit's dot, drag a line to its colour, let go, then all pairs turn green.
    enum MatchingStep: Hashable {
        case waiting
        case touch(pair: Int)
        case drag(pair: Int)
        case release(pair: Int)
        case completed

        var isCompleted: Bool { self == .completed }
        var hasStarted: Bool { self != .waiting }

        var pair: Int? {
            switch self {
            case .touch(let pair), .drag(let pair), .release(let pair): pair
            case .waiting, .completed: nil
            }
        }

        var handSpot: MatchingHandSpot {
            switch self {
            case .waiting: .offscreen
            case .touch(let pair): .fruitDot(pair: pair)
            case .drag(let pair): .colorDot(pair: pair)
            case .release(let pair): .liftedFromColorDot(pair: pair)
            case .completed: .liftedFromColorDot(pair: ComprehensionTutorial.matchingPairs.count - 1)
            }
        }

        var showsHand: Bool {
            switch self {
            case .touch, .drag, .release: true
            case .waiting, .completed: false
            }
        }

        var handIsPressing: Bool {
            switch self {
            case .touch, .drag: true
            case .waiting, .release, .completed: false
            }
        }

        func lineProgress(forPair index: Int) -> Double {
            switch self {
            case .waiting: 0
            case .completed: 1
            case .touch(let pair): index < pair ? 1 : 0
            case .drag(let pair), .release(let pair): index <= pair ? 1 : 0
            }
        }

        var activeItems: Set<String> {
            guard let current = pair else { return [] }
            var items: Set<String> = []
            for (index, matching) in ComprehensionTutorial.matchingPairs.enumerated() where index <= current {
                items.insert(matching.id)
                if lineProgress(forPair: index) >= 1 { items.insert(matching.colorId) }
            }
            return items
        }
    }

    enum MatchingHandSpot: Equatable {
        case offscreen
        case fruitDot(pair: Int)
        case colorDot(pair: Int)
        case liftedFromColorDot(pair: Int)
    }

    enum OrderingArtwork: String {
        case water
        case seed
        case flower
    }

    struct OrderingCard: Identifiable, Equatable {
        let id: String
        let title: String
        let artwork: OrderingArtwork
    }

    struct MatchingPair: Identifiable, Equatable {
        let id: String
        let fruit: String
        let fruitArtwork: String
        let colorId: String
    }

    struct MatchingColor: Identifiable, Equatable {
        let id: String
        let title: String
        let artwork: String
    }

    enum Curve: Equatable {
        case easeInOut
        case easeOut
    }

    // How long to wait before a frame and which animation curve it uses, matching the Figma prototype.
    struct Transition<Step: Equatable> {
        let step: Step
        let delay: TimeInterval
        var duration: TimeInterval = ComprehensionTutorial.animationDuration
        var curve: Curve = .easeInOut
    }

    static let orderingTitle = "Put the steps in order"
    static let orderingSubtitle = "Show how a seed becomes a flower."
    static let matchingTitle = "Find the matching pairs"
    static let matchingSubtitle = "Match each fruit to its color."

    static let openingDelay: TimeInterval = 1.5
    static let frameDelay: TimeInterval = 0.75
    static let animationDuration: TimeInterval = 0.48

    static let orderingCards = [
        OrderingCard(id: "water", title: "Water the seed.", artwork: .water),
        OrderingCard(id: "seed", title: "Plant a seed.", artwork: .seed),
        OrderingCard(id: "flower", title: "Watch it bloom.", artwork: .flower)
    ]

    static let matchingPairs = [
        MatchingPair(id: "banana", fruit: "Banana", fruitArtwork: "img_tutorial-banana", colorId: "yellow"),
        MatchingPair(id: "apple", fruit: "Apple", fruitArtwork: "img_tutorial-apple", colorId: "red"),
        MatchingPair(id: "grapes", fruit: "Grapes", fruitArtwork: "img_tutorial-grapes", colorId: "purple")
    ]

    static let matchingColors = [
        MatchingColor(id: "red", title: "Red", artwork: "img_tutorial-red"),
        MatchingColor(id: "yellow", title: "Yellow", artwork: "img_tutorial-yellow"),
        MatchingColor(id: "purple", title: "Purple", artwork: "img_tutorial-purple")
    ]

    static let orderingTransitions: [Transition<OrderingStep>] = [
        Transition(step: .pointToSeed, delay: openingDelay),
        Transition(step: .seedPlaced, delay: frameDelay),
        Transition(step: .pointToWater, delay: frameDelay),
        Transition(step: .waterPlaced, delay: frameDelay),
        Transition(step: .pointToFlower, delay: frameDelay),
        Transition(step: .completed, delay: frameDelay)
    ]

    static let matchingTransitions: [Transition<MatchingStep>] = {
        var transitions: [Transition<MatchingStep>] = []
        for pair in matchingPairs.indices {
            transitions.append(Transition(step: .touch(pair: pair), delay: pair == 0 ? 0.8 : 0.15, duration: 0.6))
            transitions.append(Transition(step: .drag(pair: pair), delay: 0.25, duration: 0.9))
            transitions.append(Transition(step: .release(pair: pair), delay: 0.2, duration: 0.3, curve: .easeOut))
        }
        transitions.append(Transition(step: .completed, delay: 0.4, duration: 0.4, curve: .easeOut))
        return transitions
    }()

    static func matchingPause(before index: Int) -> TimeInterval {
        guard matchingTransitions.indices.contains(index) else { return 0 }
        let previousAnimation = index == 0 ? 0 : matchingTransitions[index - 1].duration
        return previousAnimation + matchingTransitions[index].delay
    }
}
