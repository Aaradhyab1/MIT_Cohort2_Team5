// Foundation: for Date and Calendar.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Builds the profile rows from the saved profile, content and progress.
@Observable
@MainActor
final class ProfileOverviewViewModel {
    private(set) var name = ""
    private(set) var details = ""
    private(set) var badge = ""
    private(set) var aboutTitle = "About your child"
    private(set) var aboutRows: [ProfileRow] = []
    private(set) var learningRows: [ProfileRow] = []

    private let profile: any ProfileRepository
    private let content: any ContentRepository
    private let progress: any ProgressRepository
    private let router: AppRouter
    private let now: () -> Date

    init(
        profile: any ProfileRepository,
        content: any ContentRepository,
        progress: any ProgressRepository,
        router: AppRouter,
        now: @escaping () -> Date = Date.init
    ) {
        self.profile = profile
        self.content = content
        self.progress = progress
        self.router = router
        self.now = now
        refresh()
    }

    func refresh() {
        let child = profile.currentProfile()
        let level = child?.recommendedLevel ?? 1

        name = child?.name ?? "Your child"
        aboutTitle = "About \(child?.name ?? "your child")"
        details = [ageText(child?.dateOfBirth), child?.hearingDevice.map(Self.deviceName)]
            .compactMap { $0 }
            .joined(separator: " \u{00B7} ")
        badge = "Listening \u{00B7} Level \(level)"

        aboutRows = [
            ProfileRow(label: "Date of birth", value: child?.dateOfBirth.map { $0.formatted(.dateTime.month(.abbreviated).year()) } ?? "Not added"),
            ProfileRow(label: "Hearing device", value: child?.hearingDevice.map(Self.deviceName) ?? "Not added"),
            ProfileRow(label: "Switched on", value: child?.activationDate.map { $0.formatted(.dateTime.day().month(.abbreviated).year()) } ?? "Not added"),
        ]

        let listeningLevel = content.levels(for: .listening).first { $0.order == level }
        learningRows = [
            ProfileRow(label: "Listening", value: "Level \(level)" + (listeningLevel.map { " \u{00B7} \($0.title)" } ?? "")),
            ProfileRow(label: "Speaking", value: currentSpeakingSkill() ?? "Not started"),
        ]
    }

    func didTapSettings() {
        router.go(.settings)
    }

    func didTapBack() {
        router.back()
    }

    private func ageText(_ birth: Date?) -> String? {
        guard let birth,
              let years = Calendar.current.dateComponents([.year], from: birth, to: now()).year,
              years >= 0 else { return nil }
        return years == 1 ? "1 year old" : "\(years) years old"
    }

    private func currentSpeakingSkill() -> String? {
        let skills = content.levels(for: .speaking)
            .filter { content.exercises(inLevel: $0.id).first?.type != .conversation }
        let current = skills.first { skill in
            content.exercises(inLevel: skill.id).contains { !progress.progress(for: $0.id).isComplete }
        } ?? skills.first
        return current?.title
    }

    private static func deviceName(_ device: HearingDevice) -> String {
        switch device {
        case .hearingAid: "Hearing aid"
        case .cochlearImplant: "Cochlear implant"
        case .both: "Hearing aid and implant"
        }
    }
}
