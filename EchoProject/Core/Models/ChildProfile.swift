// Foundation: for Date and UUID.
import Foundation

// The child's hearing aid or implant, chosen during onboarding.
enum HearingDevice: String, Codable, Hashable, CaseIterable {
    case hearingAid
    case cochlearImplant
    case both
}

// The child's details saved during onboarding, including the recommended starting level.
struct ChildProfile: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String?
    var dateOfBirth: Date?
    var hearingDevice: HearingDevice?
    var activationDate: Date?
    var recommendedLevel: Int
    var onboardingCompleted: Bool
    var levelStartedAt: Date?

    init(
        id: UUID = UUID(),
        name: String? = nil,
        dateOfBirth: Date? = nil,
        hearingDevice: HearingDevice? = nil,
        activationDate: Date? = nil,
        recommendedLevel: Int = 1,
        onboardingCompleted: Bool = false,
        levelStartedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.dateOfBirth = dateOfBirth
        self.hearingDevice = hearingDevice
        self.activationDate = activationDate
        self.recommendedLevel = recommendedLevel
        self.onboardingCompleted = onboardingCompleted
        self.levelStartedAt = levelStartedAt
    }
}
