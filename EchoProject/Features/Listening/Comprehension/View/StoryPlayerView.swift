// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: a story, then its two questions; which one shows depends on the ViewModel's state.
struct StoryPlayerView: View {
    @State private var vm: StoryPlayerViewModel

    init(vm: StoryPlayerViewModel) {
        _vm = State(initialValue: vm)
    }

    // Back opens the leave overlay; the toolbar shows "Question x of y" during the questions.
    var body: some View {
        content
            .echoExerciseBackground()
            .exerciseChrome(onBack: vm.didTapBack)
            .toolbar {
                if let label = vm.questionLabel {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text(label)
                            .echoFont(.caption)
                            .foregroundStyle(EchoColor.textSecondary)
                            .fixedSize()
                    }
                    .sharedBackgroundVisibility(.hidden)
                }
            }
            .alert("Story sound", isPresented: errorIsShown) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(vm.errorMessage ?? "")
            }
    }

    private var errorIsShown: Binding<Bool> {
        Binding(
            get: { vm.errorMessage != nil },
            set: { isShown in
                if !isShown { vm.dismissError() }
            }
        )
    }

    @ViewBuilder
    // Switches between the story page, the Ordering question, the Matching question and loading or error states.
    private var content: some View {
        switch vm.state {
        case .loading:
            ProgressView()
        case .error(let message):
            Text(message)
                .echoFont(.supporting)
                .foregroundStyle(EchoColor.textSecondary)
        case .listening:
            StoryPageView(vm: vm)
        case .ordering:
            if let ordering = vm.ordering {
                OrderingQuestionView(vm: ordering)
            }
        case .matching:
            if let matching = vm.matching {
                MatchingQuestionView(vm: matching)
            }
        case .complete:
            Color.clear
        }
    }
}

// Story page: one full-screen portrait illustration, the audio bar, and the button to the questions once heard.
private struct StoryPageView: View {
    let vm: StoryPlayerViewModel

    var body: some View {
        Color.clear
            .background {
                if let page = vm.currentPage {
                    Image(page.image)
                        .resizable()
                        .scaledToFill()
                        .echoSoftContrast()
                        .clipped()
                        .ignoresSafeArea()
                        .accessibilityLabel(page.text)
                }
            }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: EchoSpacing.l) {
                StoryAudioBar(vm: vm)
                    .padding(.horizontal, 26)
                ComprehensionBottomButton(title: vm.nextButtonTitle, action: vm.didTapNext)
                    .opacity(vm.canGoNext ? 1 : 0)
                    .disabled(!vm.canGoNext)
                    .accessibilityHidden(!vm.canGoNext)
            }
        }
        .onDisappear(perform: vm.didLeaveStoryPage)
    }
}

// Audio player: play / pause / replay, a seek slider and elapsed / total time from the narrator.
private struct StoryAudioBar: View {
    let vm: StoryPlayerViewModel

    private var symbol: String {
        switch vm.playback {
        case .ready, .paused: "play.fill"
        case .playing: "pause.fill"
        case .finished: "arrow.counterclockwise"
        }
    }

    private var buttonLabel: String {
        switch vm.playback {
        case .ready: "Play the story"
        case .playing: "Pause"
        case .paused: "Keep listening"
        case .finished: "Listen again"
        }
    }

    private var position: Binding<Double> {
        Binding(get: { vm.playbackFraction }, set: { vm.didDragSlider(to: $0) })
    }

    var body: some View {
        HStack(spacing: EchoSpacing.m) {
            Button(action: vm.didTapPlay) {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(EchoColor.textOnAccent)
                    .frame(width: 52, height: 52)
                    .background(EchoColor.accentFill, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(buttonLabel)

            VStack(spacing: EchoSpacing.xs) {
                Slider(value: position, in: 0...1, onEditingChanged: { isEditing in
                    if !isEditing { vm.didReleaseSlider() }
                })
                .tint(EchoColor.accent)
                .accessibilityLabel("Story position")
                .accessibilityValue("\(vm.elapsedText) of \(vm.durationText)")
                HStack {
                    Text(vm.elapsedText)
                    Spacer()
                    Text(vm.durationText)
                }
                .echoFont(.caption)
                .foregroundStyle(EchoColor.textSecondary)
                .monospacedDigit()
                .padding(.horizontal, EchoSpacing.xxs)
            }
        }
        .padding(.horizontal, 17)
        .frame(maxWidth: .infinity, minHeight: 99)
        .background(ComprehensionColor.frostedCard, in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 1))
        .echoShadow(ComprehensionColor.frostedCardShadow)
    }
}

// Previews: silent uses the mock narrator, spoken uses the real iPhone voice.
#Preview("Story, silent") {
    let container = AppContainer.dummy(startPastOnboarding: true)
    let vm = StoryPlayerViewModel(
        exerciseId: "comprehension.story.cat-and-bird",
        content: container.content,
        narrator: MockStoryNarrationService(),
        progress: container.progress,
        router: container.router
    )
    return NavigationStack {
        StoryPlayerView(vm: vm)
    }
    .environment(container)
    .environment(container.router)
}

#Preview("Story, spoken") {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        StoryPlayerView(vm: container.makeStoryPlayerViewModel(exerciseId: "comprehension.story.cat-and-bird"))
    }
    .environment(container)
    .environment(container.router)
}
