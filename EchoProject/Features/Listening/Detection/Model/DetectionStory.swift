// Foundation: Apple's base library of common types and utilities.
import Foundation

// Where the hidden thing is (bush or house) and what appears when it is revealed.
struct DetectionStory {
    enum HidingSpot {
        case bush
        case house
    }

    struct Reveal {
        let title: String
        let subtitle: String
        let name: String
        let houseImage: String?
    }

    let hidingSpot: HidingSpot
    let readyLine: String
    let nextReadyLine: String
    let playingLine: String
    let nextLine: String
    let finishedLine: String
    let silentTitle: String
    let silentSubtitle: String?
    let reveals: [String: Reveal]

    static func forExercise(_ exerciseId: String) -> DetectionStory {
        switch exerciseId {
        case "detection.hide-and-seek.doorbell": return .doorbell
        default: return .animals
        }
    }

    static let animals = DetectionStory(
        hidingSpot: .bush,
        readyLine: "An animal is hiding.",
        nextReadyLine: "Is something hiding?",
        playingLine: "The animal is making a sound.",
        nextLine: "Let’s find another animal.",
        finishedLine: "You heard both animals!",
        silentTitle: "Nothing was hiding!",
        silentSubtitle: "It was quiet this time.",
        reveals: [:]
    )

    static let doorbell = DetectionStory(
        hidingSpot: .house,
        readyLine: "Someone is at the door.",
        nextReadyLine: "Is someone at the door?",
        playingLine: "Listen carefully…",
        nextLine: "Let’s listen for the next sound.",
        finishedLine: "You listened really well!",
        silentTitle: "It was quiet!",
        silentSubtitle: "Nobody rang the doorbell.",
        reveals: [
            "snd_doorbell": Reveal(title: "Ding-dong!", subtitle: "That was the doorbell.",
                                   name: "doorbell", houseImage: "img_house_ringing")
        ]
    )
}
