// Foundation: Apple's base library of common types and utilities.
import Foundation

// The child's profile and Quick Check result.
@MainActor
protocol ProfileRepository: AnyObject {
    func currentProfile() -> ChildProfile?
    func save(_ profile: ChildProfile)
    func quickCheckResult() -> QuickCheckResult?
    func saveQuickCheck(_ result: QuickCheckResult)
}

// Keeps the profile in memory only, so it resets when the app relaunches.
@MainActor
final class InMemoryProfileRepository: ProfileRepository {
    private var profile: ChildProfile?
    private var result: QuickCheckResult?

    init(profile: ChildProfile? = nil, result: QuickCheckResult? = nil) {
        self.profile = profile
        self.result = result
    }

    func currentProfile() -> ChildProfile? {
        profile
    }

    func save(_ profile: ChildProfile) {
        self.profile = profile
    }

    func quickCheckResult() -> QuickCheckResult? {
        result
    }

    func saveQuickCheck(_ result: QuickCheckResult) {
        self.result = result
    }
}
