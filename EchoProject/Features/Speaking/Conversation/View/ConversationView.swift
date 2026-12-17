// SwiftUI: builds this file's views and layout.
import SwiftUI
// UIKit: for UIApplication (opening Settings).
import UIKit

// Screen: the spoken role-play; draws the intro, chat, finished or recovery layout for the current phase.
struct ConversationView: View {
    @State private var vm: ConversationViewModel
    @Environment(\.openURL) private var openURL

    init(vm: ConversationViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { backdrop }
            .navigationTitle(vm.title)
            .exerciseChrome(onBack: vm.didTapBack)
            .onDisappear { vm.stopAll() }
    }

    // Full-screen scene picture, pinned so it never shifts when the chat content changes.
    private var backdrop: some View {
        GeometryReader { geometry in
            let size = geometry.size
            ZStack(alignment: .topLeading) {
                Image(backdropName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                if vm.phase == .finished, let picture = vm.finishedPictureName {
                    let height = size.height * 0.17
                    Image(picture)
                        .resizable()
                        .scaledToFit()
                        .frame(height: height)
                        .position(x: size.width / 2, y: size.height * 0.54 - height / 2)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .ignoresSafeArea()
        .transaction { $0.animation = nil }
        .accessibilityHidden(true)
    }

    private var backdropName: String {
        switch vm.phase {
        case .intro: vm.scene.introBackground
        case .finished, .micDenied, .unavailable: vm.scene.endBackground
        default: vm.backgroundImageName ?? vm.scene.turnBackground
        }
    }

    @ViewBuilder
    private var content: some View {
        switch vm.phase {
        case .intro:
            Color.clear
                .task { vm.didTapStart() }
        case .finished:
            iceCreamReady
        case .micDenied:
            message("Allow microphone access to talk to \(vm.scene.partner).",
                    button: "Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
        case .unavailable:
            message("Speech checking isn't available on this iPhone yet.",
                    button: "Go back", action: vm.didTapBack)
        default:
            chatView
        }
    }

    // Chat layout: the shopkeeper's bubble, the child's last answer and the speak controls.
    private var chatView: some View {
        VStack(spacing: EchoSpacing.m) {
            Text(vm.turnText)
                .echoFont(.caption, .semibold)
                .foregroundStyle(EchoColor.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            ShopkeeperBubble(speaker: vm.scene.speakerLabel, line: vm.shopkeeperLine,
                             onHearAgain: vm.didTapHearAgain)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, EchoSpacing.m)

            Spacer(minLength: 0)
            roundControl

            if let childLine = vm.childLine {
                childBubble(childLine)
            }

            bottom
        }
        .padding(.horizontal, EchoSpacing.screenHorizontal)
        .padding(.bottom, EchoSpacing.bottomAction)
    }

    private func childBubble(_ text: String) -> some View {
        VStack(alignment: .center, spacing: EchoSpacing.xxs) {
            Text("YOU")
                .echoFont(.caption, .semibold)
                .foregroundStyle(EchoColor.textOnAccent.opacity(0.8))
            Text(text)
                .echoFont(.body, .bold)
                .foregroundStyle(EchoColor.textOnAccent)
        }
        .padding(.horizontal, EchoSpacing.l)
        .padding(.vertical, EchoSpacing.s)
        .background(EchoColor.accentFill, in: .rect(cornerRadius: 22))
        .frame(maxWidth: .infinity, alignment: .center)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("You said \(text)")
    }

    @ViewBuilder
    // Mic button while waiting, red stop button while recording.
    private var roundControl: some View {
        switch vm.phase {
        case .preparing, .checking:
            ProgressView()
                .controlSize(.large)
                .frame(height: 80)
        case .recording:
            SpeakingControlButton(control: .stop, action: vm.didTapStop)
        default:
            Color.clear.frame(height: 80)
        }
    }

    @ViewBuilder
    // Status line under the controls: listening, checking, or the shopkeeper talking.
    private var bottom: some View {
        VStack(spacing: EchoSpacing.s) {
            if let notice = vm.notice {
                Text(notice)
                    .echoFont(.supporting)
                    .foregroundStyle(EchoColor.speakingBody)
                    .multilineTextAlignment(.center)
            }

            switch vm.phase {
            case .recording:
                Text("I'm listening… say your answer.")
                    .echoFont(.body)
                    .foregroundStyle(EchoColor.speakingBody)
            case .checking:
                Text("Checking…")
                    .echoFont(.body)
                    .foregroundStyle(EchoColor.speakingBody)
            case .shopkeeperTalking:
                Text(vm.listenText)
                    .echoFont(.body)
                    .foregroundStyle(EchoColor.speakingBody)
            default:
                if vm.needsTapToSpeak { tapToSpeakCapsule }
            }
        }
        .frame(minHeight: 58)
    }

    private var tapToSpeakCapsule: some View {
        Button(action: vm.didTapSpeak) {
            VStack(spacing: EchoSpacing.xxs) {
                Text("Tap to speak")
                    .echoFont(.supporting, .bold)
                    .foregroundStyle(EchoColor.accent)
                Text(vm.prompt)
                    .echoFont(.supporting)
                    .foregroundStyle(EchoColor.textSecondary)
            }
            .multilineTextAlignment(.center)
            .padding(.vertical, EchoSpacing.s)
            .padding(.horizontal, EchoSpacing.l)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Capsule())
    }

    // End screen: the order built from the child's choices and a button back to home.
    private var iceCreamReady: some View {
        VStack(spacing: EchoSpacing.l) {
            Spacer(minLength: 0)

            VStack(spacing: EchoSpacing.s) {
                Text(vm.scene.endTitle)
                    .echoFont(.title, .bold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(vm.scene.endLine)
                    .echoFont(.subheading, .semibold)
                    .foregroundStyle(EchoColor.textPrimary)
                ChoiceChipsRow(choices: vm.order)
                    .padding(.top, EchoSpacing.xs)
            }
            .multilineTextAlignment(.center)
            .padding(EchoSpacing.l)
            .frame(maxWidth: .infinity)
            .glassEffect(.regular, in: .rect(cornerRadius: 28))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(vm.scene.spokenEnding) \(vm.orderSummary).")

            Button("Back to home", action: vm.didTapDone)
                .buttonStyle(.echoPrimary)
        }
        .padding(.horizontal, EchoSpacing.screenHorizontal)
        .padding(.bottom, EchoSpacing.bottomAction)
    }

    // Recovery screen for mic denied or speech unavailable, with one action button.
    private func message(_ text: String, button: String, action: @escaping () -> Void) -> some View {
        VStack(spacing: EchoSpacing.l) {
            Spacer()
            Text(text)
                .echoFont(.body)
                .foregroundStyle(EchoColor.speakingBody)
                .multilineTextAlignment(.center)
            Button(button, action: action)
                .buttonStyle(.echoPrimary)
            Spacer()
        }
        .padding(.horizontal, EchoSpacing.screenHorizontal)
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        ConversationView(vm: container.makeConversationViewModel(exerciseId: "conversation.ice-cream-shop"))
    }
    .environment(container)
    .environment(container.router)
}
