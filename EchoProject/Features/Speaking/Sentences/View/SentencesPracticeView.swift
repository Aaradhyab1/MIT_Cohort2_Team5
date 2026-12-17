// SwiftUI: builds this file's views and layout.
import SwiftUI
// UIKit: for UIApplication (opening Settings).
import UIKit

// Screen: read a passage aloud while words light up; shows the completion view once a passage is scored.
struct SentencesPracticeView: View {
    @State private var vm: SentencesPracticeViewModel
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    init(vm: SentencesPracticeViewModel) {
        _vm = State(initialValue: vm)
    }

    // The position label sits in the nav bar; leaving the app pauses reading.
    var body: some View {
        Group {
            if let result = vm.result {
                SentencesCompletionView(
                    result: result,
                    continueTitle: vm.continueTitle,
                    onTryAgain: vm.didTapTryAgain,
                    onContinue: vm.didTapContinue
                )
            } else {
                practice
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .echoExerciseBackground()
        .exerciseChrome(showsBack: vm.result == nil, onBack: vm.didTapBack)
        .toolbar {
            if vm.result == nil, let position = vm.positionText {
                ToolbarItem(placement: .topBarTrailing) {
                    Text(position)
                        .echoFont(.body, .bold)
                        .foregroundStyle(EchoColor.textPrimary)
                        .fixedSize()
                }
                .sharedBackgroundVisibility(.hidden)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: vm.readCount)
        .animation(reduceMotion ? nil : .snappy(duration: 0.25), value: vm.phase)
        .sheet(item: $vm.selectedWord, onDismiss: vm.didCloseSheet) { word in
            PronunciationSheet(
                word: word,
                isPlaying: vm.isSayingWord,
                onHear: vm.didTapHearPronunciation,
                onClose: vm.didCloseSheet
            )
        }
        .onDisappear { vm.stopAll() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background { vm.pause() }
        }
    }

    // Only the passage scrolls; the mic and status stay pinned at the bottom.
    private var practice: some View {
        ScrollView {
            passage
                .padding(.horizontal, EchoSpacing.screenHorizontal + 4)
                .padding(.top, 20)
                .padding(.bottom, EchoSpacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 20) {
                controls
                bottomButtons
            }
            .padding(.top, EchoSpacing.m)
        }
    }

    private var passage: some View {
        ReadingPassageCard(words: vm.words, highlight: vm.highlight(for:), onTapWord: vm.didTapWord)
            .padding(.top, 84)
            .overlay(alignment: .topLeading) {
                Image("img_leo_speaking_3d")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 104)
                    .shadow(color: Color(hex: 0x0D2E1A, opacity: 0.18), radius: 4, y: 3)
                    .padding(.leading, 8)
                    .accessibilityHidden(true)
            }
    }

    // Mic button and the reading status line with a live recording dot.
    private var controls: some View {
        VStack(spacing: 12) {
            if vm.showsMicrophone {
                SpeakingControlButton(control: vm.isReading ? .stop : .microphone, action: vm.didTapMicrophone)
                    .accessibilityLabel(vm.isReading ? "Pause reading" : "Read aloud")
                    .contentTransition(.symbolEffect(.replace))
            }
            if let status = vm.status {
                HStack(spacing: EchoSpacing.s) {
                    if vm.isReading {
                        Circle()
                            .fill(EchoColor.speakingStop)
                            .frame(width: 10, height: 10)
                            .phaseAnimator([1.0, 0.35]) { dot, opacity in
                                dot.opacity(reduceMotion ? 1 : opacity)
                            } animation: { _ in .easeInOut(duration: 0.7) }
                            .accessibilityHidden(true)
                    }
                    Text(status)
                        .echoFont(.body, .semibold)
                        .foregroundStyle(vm.isReading ? Color.black : EchoColor.speakingBody)
                        .multilineTextAlignment(.center)
                        .contentTransition(.opacity)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    // Recovery buttons when the microphone is not allowed.
    private var bottomButtons: some View {
        VStack(spacing: EchoSpacing.buttonStack) {
            switch vm.phase {
            case .micDenied:
                Button("Try microphone again", action: vm.startReading)
                    .buttonStyle(.echoPrimary)
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.speakingSecondary)
            default:
                EmptyView()
            }
        }
        .padding(.horizontal, 40)
        .padding(.bottom, EchoSpacing.bottomAction)
    }
}

private struct SentencesFlowPreview: View {
    @State private var container = AppContainer.dummy(startPastOnboarding: true)

    var body: some View {
        @Bindable var router = container.router
        NavigationStack(path: $router.speakingPath) {
            RouteDestinationView(route: .exercise(exerciseId: "sentences.paragraphs"))
                .navigationDestination(for: Route.self) { route in
                    RouteDestinationView(route: route)
                }
        }
        .environment(container)
        .environment(container.router)
    }
}

#Preview("Sentences · full flow") {
    SentencesFlowPreview()
}
