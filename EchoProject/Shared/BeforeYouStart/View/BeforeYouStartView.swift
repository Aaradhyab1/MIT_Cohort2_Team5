// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: How to play, shown before every exercise; artwork, title, time and rounds, steps, and Start.
struct BeforeYouStartView: View {
    @State private var vm: BeforeYouStartViewModel

    init(vm: BeforeYouStartViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                intro
                howToPlay
                    .padding(.top, EchoSpacing.section)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, EchoSpacing.screenHorizontal)
            .padding(.top, EchoSpacing.xxl)
            .padding(.bottom, EchoSpacing.l)
        }
        .scrollBounceBehavior(.basedOnSize)
        .echoBottomActions {
            startButton
        }
        .echoScreenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }

    private var intro: some View {
        VStack(spacing: EchoSpacing.l) {
            artwork
            VStack(spacing: EchoSpacing.m) {
                titleBlock
                metaPills
            }
        }
    }

    private var artwork: some View {
        EchoArtwork(imageName: vm.illustration, cornerRadius: 84)
            .frame(width: 168, height: 168)
            .overlay(Circle().strokeBorder(.white, lineWidth: 4))
    }

    private var titleBlock: some View {
        VStack(spacing: 6) {
            Text(vm.eyebrow)
                .echoFont(.caption, .semibold)
                .foregroundStyle(EchoColor.accent)
            Text(vm.title)
                .echoFont(.title, .bold)
                .foregroundStyle(EchoColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(vm.summary)
                .echoFont(.body)
                .foregroundStyle(EchoColor.textSecondary)
        }
        .multilineTextAlignment(.center)
    }

    private var metaPills: some View {
        HStack(spacing: 6) {
            ForEach(vm.metaPills, id: \.self) { text in
                Text(text)
                    .echoFont(.caption, .semibold)
                    .foregroundStyle(EchoColor.accent)
                    .padding(.vertical, 5)
                    .padding(.horizontal, 10)
                    .background(EchoColor.pillSurfaceTinted, in: Capsule())
            }
        }
    }

    private var howToPlay: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("How to play")
                .echoFont(.body, .semibold)
                .foregroundStyle(EchoColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            ForEach(vm.steps) { step in
                StepRow(step: step)
            }
        }
        .padding(EchoSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .echoCard(cornerRadius: EchoRadius.cardLarge)
    }

    private var startButton: some View {
        Button("Start", action: vm.start)
            .buttonStyle(.echoPrimary)
    }
}

// One numbered How to play step.
private struct StepRow: View {
    let step: ExerciseInstructions.Step

    var body: some View {
        HStack(alignment: .top, spacing: EchoSpacing.m) {
            Text(step.number, format: .number)
                .echoFont(.caption, .semibold)
                .foregroundStyle(EchoColor.textOnAccent)
                .frame(width: 28, height: 28)
                .background(EchoColor.accent, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: EchoSpacing.xxs) {
                Text(step.title)
                    .echoFont(.supporting, .semibold)
                    .foregroundStyle(EchoColor.textPrimary)
                Text(step.detail)
                    .echoFont(.supporting)
                    .foregroundStyle(EchoColor.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Step \(step.number): \(step.title). \(step.detail)")
    }
}

#Preview("Animals") {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        BeforeYouStartView(vm: container.makeBeforeYouStartViewModel(exerciseId: "identification.animals"))
    }
    .environment(container)
    .environment(container.router)
}

#Preview("Large text") {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        BeforeYouStartView(vm: container.makeBeforeYouStartViewModel(exerciseId: "identification.animals"))
    }
    .dynamicTypeSize(.accessibility2)
    .environment(container)
    .environment(container.router)
}
