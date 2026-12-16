import Foundation
import Observation

/// Parent Settings (Figma: 15 · Profile & Settings › Settings).
/// Switches are saved on this iPhone. They don't change app behaviour yet: reminders,
/// sound effects, music and haptics are wired up later.
@Observable
@MainActor
final class SettingsViewModel {
    private enum Key {
        static let dailyReminder = "settings.dailyReminder"
        static let soundEffects = "settings.soundEffects"
        static let backgroundMusic = "settings.backgroundMusic"
        static let haptics = "settings.haptics"
    }

    var dailyReminder: Bool { didSet { defaults.set(dailyReminder, forKey: Key.dailyReminder) } }
    var soundEffects: Bool { didSet { defaults.set(soundEffects, forKey: Key.soundEffects) } }
    var backgroundMusic: Bool { didSet { defaults.set(backgroundMusic, forKey: Key.backgroundMusic) } }
    var haptics: Bool { didSet { defaults.set(haptics, forKey: Key.haptics) } }

    /// TODO: let the parent pick the time once reminders are built.
    let reminderTime = "5:00 PM"
    let version: String
    var isResetConfirmationShown = false

    private let childName: String
    private let defaults: UserDefaults
    private let progress: any ProgressRepository
    private let router: AppRouter

    init(
        profile: any ProfileRepository,
        progress: any ProgressRepository,
        router: AppRouter,
        defaults: UserDefaults = .standard,
        bundle: Bundle = .main
    ) {
        self.defaults = defaults
        self.progress = progress
        self.router = router
        self.childName = profile.currentProfile()?.name ?? "your child"
        self.version = "Version \(bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")"
        dailyReminder = defaults.object(forKey: Key.dailyReminder) as? Bool ?? true
        soundEffects = defaults.object(forKey: Key.soundEffects) as? Bool ?? true
        backgroundMusic = defaults.object(forKey: Key.backgroundMusic) as? Bool ?? false
        haptics = defaults.object(forKey: Key.haptics) as? Bool ?? true
    }

    var reminderNote: String { "Get a gentle nudge to practise with \(childName) each day." }
    var resetNote: String { "Clears \(childName)'s levels and scores. You can't undo this." }
    var resetMessage: String { "All of \(childName)'s scores and progress will be cleared." }

    func didTapReset() {
        isResetConfirmationShown = true
    }

    /// Clears scores and progress, then goes back to Home.
    func didConfirmReset() {
        progress.resetAll()
        router.popToRoot()
    }
}
