import SwiftUI
import UIKit    // UIApplication.openSettingsURLString

/// Words practice with real speech checking. 
/// Draws one layout per `WordsPracticePhase`; all decisions live in WordsPracticeViewModel.
struct WordsPracticeView: View {
    @State private var vm: WordsPracticeViewModel /* Stores the screen’s view model in vm. @State tells SwiftUI to keep track of changes that affect this view. private means other code shouldn’t access this property directly. var declares a property that can change. */
    
    @Environment(\.openURL) private var openURL /* Gets SwiftUI’s openURL action from the environment and stores it in openURL. The screen uses it to open Settings. */

    init(vm: WordsPracticeViewModel) /* Defines how to create this screen. Whoever creates it must provide a WordsPracticeViewModel. */ {
        
        _vm = State(initialValue: vm) /* Puts the provided view model into the @State property. The underscore accesses the property wrapper itself, so it can be initialized. */
        
    }

    var body: some View {
        practiceView /// Uses the layout defined later in the file.
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .echoExerciseBackground()
            .exerciseChrome(showsBack: !isFinished, onBack: vm.didTapBack) /* Adds shared exercise navigation elements. showsBack: !isFinished means show the back button unless the practice is finishe. onBack: vm.didTapBack tells the back button to call the view model’s didTapBack method when tapped. */
            .toolbar {
                // "Word 1" in the navigation bar, on the same line as the back chevron.
                if !isFinished {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text(vm.positionText)
                            .echoFont(.body, .bold)
                            .foregroundStyle(EchoColor.textPrimary)
                            .fixedSize() /// Sets the text’s font, color, and sizing behavior. These affect how the word position looks.
                    }
                    .sharedBackgroundVisibility(.hidden)   // plain text, no glass bubble
                }
            }
            .task { await vm.onAppear() } /// When SwiftUI starts showing this view, it runs vm.onAppear(). await means this call may need to wait while speech preparation finishes.
            
            .onDisappear { vm.stopAll() } /// When this view disappears, it asks the view model to stop ongoing work, such as recording or speech playback.
        
    }

    private var isFinished: Bool {
        if case .finished = vm.phase { return true } /// Checks whether the current phase is .finished. If it is, the value is true.
        
        return false
    }

    // Practice

    private var practiceView: some View { /// Defines the main screen layout as a private view property

        VStack(spacing: EchoSpacing.l) {
            SpeakingHeader(title: vm.word, subtitle: vm.instruction) /// Shows a header. The current word becomes the title, and the current instruction becomes the subtitle.
            
            SpeakingAvatar(imageName: "img_mia_calling", size: 200)
            
            middle /// Shows the control appropriate for the current practice phase. The middle property is defined below.
            
            Spacer(minLength: 0) /// Adds flexible empty space
            
            bottomButtons /// Shows the buttons appropriate for the current phase.
        }
        .padding(.horizontal, EchoSpacing.screenHorizontal)
        // "Record" / "Next word" sit right on the safe area's bottom edge, just above the
        // home indicator: 16 pt lower than before, where they looked too high.
    }

    /// The control under the character, which changes with each step.
    
    @ViewBuilder /// Defines a private view property that can return different views. @ViewBuilder allows the branches below to produce different SwiftUI layouts
    
    private var middle: some View {
        
        switch vm.phase { /// Checks the current practice phase and chooses what to show
        
        case .preparing, .checking: /// While speech is preparing or checking the recording, show a large progress indicator
            ProgressView()
                .controlSize(.large)
        
        case .listen: /// In the listen phase, show a Play button. Tapping it calls vm.didTapPlay
            SpeakingControlButton(control: .play, label: "Play", action: vm.didTapPlay)
        
        case .playing: /// While the word is being spoken, show a Pause button. Tapping it calls vm.didTapPause.
            SpeakingControlButton(control: .pause, action: vm.didTapPause)
        
        case .listened: /// After the child has heard the word, show a button to hear it again.
            SpeakingReplayButton(label: "Listen Again", action: vm.didTapPlay)
        
        case .readyToRecord, .noVoice, .recordingFailed: /// In these phases, show a microphone button so the child can start recording or try again.
            SpeakingControlButton(control: .microphone, action: vm.didTapMicrophone)
        
        case .notUnderstood: /// If something was recorded but the app could not understand it, show a control for replaying the recording.
            RecordingReplayRow(duration: vm.recordingDuration, isPlaying: vm.isPlayingRecording,
                               action: vm.didTapPlayRecording)
                .frame(maxWidth: 220)   // compact pill, not full width
       
        case .recording: /// While recording, show a Stop button and a waveform animation.
            SpeakingControlButton(control: .stop, action: vm.didTapStop)
            RecordingWaveform()
        
        case .result(.correct): /// This branch applies when the phase is a result and the verdict is correct.
            RecordingReplayRow(duration: vm.recordingDuration, isPlaying: vm.isPlayingRecording,
                               action: vm.didTapPlayRecording)
                .frame(maxWidth: 220)   // compact pill, not full width
            heardLabel
        
        case .result: /// This branch handles other results, such as close or incorrect.
            SpeakingReplayButton(label: "Retry", action: vm.didTapTryAgain)
            heardLabel
        
        case .help, .guidedHelp: /// Use this branch while pronunciation help is being shown or spoken aloud.
            SoundChipsCard(chips: vm.soundChips, hint: vm.hint,
                           highlightedIndex: vm.highlightedSoundIndex, onTapChip: vm.didTapSound)
        
        case .micDenied, .unavailable, .finished: /// For these phases, show no middle control.
            EmptyView()
        }
    }

    @ViewBuilder
    private var heardLabel: some View { /// Defines a small view for the recognized words.
        if let heard = vm.heardDescription {
            Text(heard)
                .echoFont(.supporting)
                .foregroundStyle(EchoColor.speakingBody)
        }
    }

    // Bottom buttons

    @ViewBuilder
    private var bottomButtons: some View { /// Defines the bottom-button area. It can show different buttons depending on the phase.
        VStack(spacing: EchoSpacing.buttonStack) {
            switch vm.phase {
            
            case .listened:
                Button("Record", action: vm.didTapRecord)
                    .buttonStyle(.echoPrimary)
            
            case .result(.correct):
                Button(vm.isLastItem ? "Finish" : "Next word", action: vm.didTapNext)
                    .buttonStyle(.echoPrimary)
            
            case .result:
                Button("Continue", action: vm.didTapNext)
                    .buttonStyle(.echoPrimary)
                Button("Hear pronunciation", action: vm.didTapHearPronunciation)
                    .buttonStyle(.speakingSecondary)
            
            case .help, .guidedHelp, .noVoice, .notUnderstood, .recordingFailed:
                Button("Try again", action: vm.didTapTryAgain)
                    .buttonStyle(.echoPrimary)
            
            case .micDenied:
                Button("Try microphone again", action: vm.didTapMicrophone)
                    .buttonStyle(.echoPrimary)
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.speakingSecondary)
            
            case .unavailable:
                Button("Go back", action: vm.didTapGoBack)
                    .buttonStyle(.echoPrimary)
            default:
                EmptyView()
            }
        }
        // Room for two buttons is always kept, with the main button at the top. So
        // "Hear pronunciation" (shown only after a wrong answer) appears in space that is
        // already there: the main button and everything above it never move.
        .frame(minHeight: EchoSize.buttonHeight * 2 + EchoSpacing.buttonStack, alignment: .top)
        .padding(.horizontal, 40)
    }
}

#Preview("Words") {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        WordsPracticeView(vm: container.makeWordsPracticeViewModel(exerciseId: "words.two-syllable"))
    }
    .environment(container)
    .environment(container.router)
}
