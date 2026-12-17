// Foundation: Apple's base library of common types and utilities.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Composition root: creates every repository and service once; each feature's make…ViewModel factory lives in its own folder as an extension.
@Observable
@MainActor
final class AppContainer {
    let router: AppRouter
    let content: any ContentRepository
    let profile: any ProfileRepository
    let progress: any ProgressRepository
    let audio: any AudioPlaybackService
    let recording: any RecordingService
    let speech: any SpeechRecognitionService
    let voice: any SpeechSynthesisService
    let narrator: any StoryNarrationService
    let reader: any ReadAloudService
    let vowelCheck: any VowelCheckService

    let dummyRecording: DummyRecordingService?

    init(
        router: AppRouter,
        content: any ContentRepository,
        profile: any ProfileRepository,
        progress: any ProgressRepository,
        audio: any AudioPlaybackService,
        recording: any RecordingService,
        speech: any SpeechRecognitionService,
        voice: any SpeechSynthesisService,
        narrator: any StoryNarrationService,
        reader: (any ReadAloudService)? = nil,
        vowelCheck: (any VowelCheckService)? = nil,
        dummyRecording: DummyRecordingService? = nil
    ) {
        self.router = router
        self.content = content
        self.profile = profile
        self.progress = progress
        self.audio = audio
        self.recording = recording
        self.speech = speech
        self.voice = voice
        self.narrator = narrator
        self.reader = reader ?? DummyReadAloudService()
        self.vowelCheck = vowelCheck ?? DummyVowelCheckService()
        self.dummyRecording = dummyRecording
    }

    // Builds the app's data and services: in-memory dummy content, and either live iPhone speech services or silent stand-ins for previews and tests.
    static func dummy(startPastOnboarding: Bool = false, liveSpeech: Bool = false,
                      demo: DemoProfile? = nil) -> AppContainer {
        let content = InMemoryContentRepository()
        let router = AppRouter(isOnboardingComplete: startPastOnboarding)
        let startProfile = demo?.profile ?? DummyData.sampleProfile
        let profile = InMemoryProfileRepository(profile: startPastOnboarding ? startProfile : nil)
        let progress = InMemoryProgressRepository(
            content: content,
            sessions: demo?.sessions() ?? DummyData.sessionHistory()
        )

        if liveSpeech {
            return AppContainer(
                router: router,
                content: content,
                profile: profile,
                progress: progress,
                audio: BundleAudioPlaybackService(),
                recording: LiveRecordingService(),
                speech: LiveSpeechRecognitionService(),
                voice: SystemSpeechSynthesisService(),
                narrator: SpeechStoryNarrationService(),
                reader: LiveReadAloudService(),
                vowelCheck: LiveVowelCheckService()
            )
        }

        let recording = DummyRecordingService()
        return AppContainer(
            router: router,
            content: content,
            profile: profile,
            progress: progress,
            audio: DummyAudioPlaybackService(),
            recording: recording,
            speech: DummySpeechRecognitionService(),
            voice: DummySpeechSynthesisService(),
            narrator: MockStoryNarrationService(),
            dummyRecording: recording
        )
    }

    // Lets RouteDestinationView pick the right exercise screen without reading a repository itself.
    func exerciseType(for exerciseId: String) -> ExerciseType? {
        content.exercise(id: exerciseId)?.type
    }

    func levelId(for exerciseId: String) -> String? {
        content.exercise(id: exerciseId)?.levelId
    }
}
