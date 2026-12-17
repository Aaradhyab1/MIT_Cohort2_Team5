// Foundation: Apple's base library of common types and utilities.
import Foundation
// CoreGraphics: for CGFloat.
import CoreGraphics

// Which pictures the completion screen shows for each exercise or level and result.
struct CompletionArtwork {
    let images: [String]
    var width: CGFloat = 170
    var height: CGFloat = 174
    var lift: CGFloat = 0
    var circular = false

    static let echoStarCard = CompletionArtwork(images: ["img_echo_star_card"], width: 188, height: 121)

    static func artwork(exerciseId: String, levelId: String?, outcome: Outcome) -> CompletionArtwork {
        switch exerciseId {
        case "detection.hide-and-seek.doorbell":
            switch outcome {
            case .greatJob:
                return CompletionArtwork(images: ["img_house_ringing"], width: 260, height: 216, lift: 70)
            case .almostThere:
                return CompletionArtwork(images: ["img_house"], width: 260, height: 216, lift: 70)
            case .keepPractising:
                return CompletionArtwork(images: [])
            }
        default:
            break
        }

        switch levelId {
        case "listening.detection":
            switch outcome {
            case .greatJob: return CompletionArtwork(images: ["img_dog_happy", "img_cat_happy"])
            case .almostThere: return CompletionArtwork(images: ["img_dog_worried", "img_cat_worried"])
            case .keepPractising: return CompletionArtwork(images: [])
            }
        case "listening.differentiation":
            return .echoStarCard
        case "listening.identification":
            return .echoStarCard
        case "listening.comprehension":
            return .echoStarCard
        case "speaking.words":
            return CompletionArtwork(images: [outcome == .greatJob ? "img_speaking_girl_proud" : "img_speaking_cheer_girl"])
        default:
            return CompletionArtwork(images: [])
        }
    }
}
