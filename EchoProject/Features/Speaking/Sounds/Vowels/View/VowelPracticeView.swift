// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: meet a sound friend, hear its sound, then say it three times to bring it home.
struct VowelPracticeView: View {
    @State private var vm: VowelPracticeViewModel

    init(vm: VowelPracticeViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 0) {
            positionLabel
            header
                .padding(.top, EchoSpacing.s)
            artwork
                .frame(maxHeight: .infinity)
            controls
                .frame(minHeight: 84, alignment: .bottom)
                .padding(.bottom, EchoSpacing.bottomAction)
        }
        .padding(.horizontal, EchoSpacing.screenHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .echoExerciseBackground()
        .exerciseChrome(onBack: vm.didTapBack)
        .animation(.easeInOut(duration: 0.25), value: vm.phase)
        .onDisappear(perform: vm.onDisappear)
    }

    @ViewBuilder
    private var positionLabel: some View {
        let showsPosition = vm.phase != .finished
        Text(vm.positionText)
            .echoFont(.supporting)
            .foregroundStyle(EchoColor.speakingBody)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .opacity(showsPosition ? 1 : 0)
            .accessibilityHidden(!showsPosition)
    }

    // Title and subtitle; a hidden copy reserves space so the path never moves between states.
    private var header: some View {
        ZStack(alignment: .top) {
            SpeakingHeader(title: "Title", subtitle: "Line one\nLine two")
                .hidden()
                .accessibilityHidden(true)
            SpeakingHeader(title: vm.title, subtitle: vm.subtitle)
        }
    }

    @ViewBuilder
    // Meet screen shows the friend; practice shows the path; the end shows the stickers.
    private var artwork: some View {
        switch vm.phase {
        case .meet, .playing, .micDenied:
            VStack(spacing: EchoSpacing.l) {
                EchoAssetImage(name: vm.friend.meetImage)
                    .frame(width: 260, height: 240)
                VowelPill(vowel: vm.friend.vowel)
            }

        case .ready, .listening, .tryAgain:
            pathWithCounter

        case .reachedGoal:
            if let image = vm.friend.celebrateImage {
                VStack(spacing: EchoSpacing.l) {
                    EchoAssetImage(name: image)
                        .frame(width: 260, height: 240)
                    SayItCounter(count: vm.goodTries, total: VowelPracticeViewModel.triesPerFriend)
                }
            } else {
                pathWithCounter
            }

        case .finished:
            VStack(spacing: EchoSpacing.xl) {
                EchoAssetImage(name: "img_vowel_leo_celebrate")
                    .frame(width: 300, height: 260)
                HStack(spacing: EchoSpacing.l) {
                    ForEach(vm.friends) { friend in
                        FriendSticker(image: friend.travelImage)
                    }
                }
            }
        }
    }

    private var pathWithCounter: some View {
        VStack(spacing: EchoSpacing.xl) {
            SoundPathView(stops: vm.stops, progress: vm.pathProgress,
                          travelImage: vm.friend.travelImage, goalImage: vm.friend.goalImage)
                .frame(height: 220)
            let showsReplay = vm.phase == .tryAgain
            SpeakingReplayButton(label: "Listen again", action: vm.didTapListenAgain)
                .opacity(showsReplay ? 1 : 0)
                .disabled(!showsReplay)
                .accessibilityHidden(!showsReplay)
            SayItCounter(count: vm.goodTries, total: VowelPracticeViewModel.triesPerFriend)
        }
    }

    @ViewBuilder
    // Bottom control for the current phase: play, pause, mic, Next sound or Done.
    private var controls: some View {
        switch vm.phase {
        case .meet:
            SpeakingControlButton(control: .play, action: vm.didTapPlay)
        case .playing:
            SpeakingControlButton(control: .pause, action: vm.didTapPause)
        case .ready, .listening:
            VowelMicButton(isActive: vm.isMicActive, action: vm.didTapMicrophone)
        case .tryAgain:
            VowelMicButton(isActive: false, action: vm.didTapMicrophone)
        case .reachedGoal:
            Button(vm.nextButtonTitle, action: vm.didTapNext)
                .buttonStyle(.echoPrimary)
        case .micDenied:
            Button("Try again", action: vm.didTapMicrophone)
                .buttonStyle(.echoPrimary)
        case .finished:
            Button("Done", action: vm.didTapDone)
                .buttonStyle(.echoPrimary)
        }
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        VowelPracticeView(vm: container.makeVowelPracticeViewModel(exerciseId: "sounds.vowel"))
    }
    .environment(container)
    .environment(container.router)
}
