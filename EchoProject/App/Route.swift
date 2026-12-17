// Foundation: Apple's base library of common types and utilities.
import Foundation

// Every screen that can be pushed; RouteDestinationView turns each case into its screen.
enum Route: Hashable {
    case childProfile
    case choosePath
    case quickCheck
    case quickCheckResult

    case levelLibrary(levelId: String)
    case exerciseCollection(levelId: String, collection: String)
    case beforeYouStart(exerciseId: String)
    case exercise(exerciseId: String)
    case completion(exerciseId: String, outcome: Outcome)
    case comprehensionHub
    case earlierLevels(beforeLevel: Int)

    case profile
    case settings

    case listeningProgress
    case speakingProgress
}
