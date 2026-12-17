// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: Identification; hear a sound and tap the matching picture on the meadow.
struct PictureChoiceView: View {
    @State private var vm: PictureChoiceViewModel

    init(vm: PictureChoiceViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        Group {
            if let learning = vm.learning {
                LearnSoundsView(vm: learning)
                    .transition(.opacity)
            } else {
                game
                    .transition(.opacity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .animation(.easeInOut(duration: 0.3), value: vm.learning == nil)
        .onDisappear { vm.stopAll() }
    }

    private var game: some View {
        ZStack {
            meadow

            VStack(spacing: 0) {
                header
                    .padding(.top, 4)

                audioButton
                    .frame(height: 64)
                    .padding(.top, 48)

                Text(vm.title)
                    .echoFont(.heading, .bold)
                    .foregroundStyle(Color(hex: 0x181F2F))
                    .padding(.top, 22)

                Text(vm.helper)
                    .echoFont(.supporting, .semibold)
                    .foregroundStyle(helperColor)
                    .padding(.top, 20)

                Spacer(minLength: 0)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, EchoSpacing.screenHorizontal)
        }
        .animation(.easeInOut(duration: 0.25), value: vm.phase)
    }

    private var header: some View {
        HStack {
            EchoIconButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: vm.backTapped)
            Spacer()
            Text(vm.progressText)
                .echoFont(.supporting)
                .foregroundStyle(EchoColor.textPrimary)
        }
        .frame(height: 50)
    }

    @ViewBuilder
    private var audioButton: some View {
        switch vm.audioControl {
        case .listening:
            ListeningWaveform()
                .accessibilityLabel("Listening")
        case .play, .replay:
            Button(action: vm.playTapped) {
                Image(systemName: vm.audioControl == .play ? "play.fill" : "arrow.counterclockwise")
                    .font(.system(size: 24, weight: .semibold))
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.circle)
            .controlSize(.large)
            .disabled(!vm.canPlay)
            .accessibilityLabel(vm.audioControl == .play ? "Play the sound" : "Play the sound again")
        }
    }

    private var helperColor: Color {
        switch vm.helperTone {
        case .normal: return EchoColor.textPrimary
        case .wrong: return Color(hex: 0xD70015)
        case .correct: return Color(hex: 0x248A3D)
        }
    }

    private var meadow: some View {
        MeadowCanvas {
            ForEach(vm.pictures) { picture in
                GroundView(ground: picture.ground)
            }
            ForEach(vm.pictures) { picture in
                pictureButton(picture).placed(in: picture.artFrame)
            }
        }
    }

    private func pictureButton(_ picture: PictureChoiceViewModel.Picture) -> some View {
        Button {
            vm.pictureTapped(picture.id)
        } label: {
            if let art = picture.art {
                ZStack {
                    if let color = outlineColor(picture.highlight) {
                        OutlineBehind(art: art, color: color)
                    }
                    Image(art)
                        .resizable()
                        .scaledToFit()
                }
            } else {
                Text(picture.label)
                    .echoFont(.body, .semibold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .padding(.horizontal, EchoSpacing.m)
                    .padding(.vertical, EchoSpacing.s)
                    .background(.white.opacity(0.8), in: Capsule())
                    .overlay(Capsule().stroke(outlineColor(picture.highlight) ?? .clear, lineWidth: 3))
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .buttonStyle(.plain)
        .allowsHitTesting(picture.canTap)
        .accessibilityLabel(picture.label)
    }

    private func outlineColor(_ highlight: PictureChoiceViewModel.Picture.Highlight) -> Color? {
        switch highlight {
        case .none: return nil
        case .wrong: return Color(hex: 0xFF3B30)
        case .correct: return Color(hex: 0x34C759)
        }
    }
}

// Animated bars while the sound plays.
private struct ListeningWaveform: View {
    private let heights: [CGFloat] = [14, 24, 38, 26, 46, 32, 56, 40, 50, 40, 56, 32, 46, 26, 38, 24, 14]
    @State private var bouncing = false

    var body: some View {
        HStack(spacing: 5) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule()
                    .fill(Color(hex: 0x007AFF))
                    .frame(width: 4, height: heights[index])
                    .scaleEffect(y: bouncing ? 1 : 0.45)
                    .animation(
                        .easeInOut(duration: 0.45)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index % 5) * 0.08),
                        value: bouncing
                    )
            }
        }
        .frame(width: 148, height: 56)
        .onAppear { bouncing = true }
    }
}

// Preview of the whole Identification flow.
private struct IdentificationFlowPreview: View {
    var exerciseId = "identification.instruments"
    @State private var container = AppContainer.dummy(startPastOnboarding: true)

    var body: some View {
        @Bindable var router = container.router
        NavigationStack(path: $router.listeningPath) {
            RouteDestinationView(route: .exercise(exerciseId: exerciseId))
                .navigationDestination(for: Route.self) { route in
                    RouteDestinationView(route: route)
                }
        }
        .environment(container)
        .environment(container.router)
    }
}

#Preview("Identification · Instruments") {
    IdentificationFlowPreview()
}

#Preview("Identification · Animals") {
    IdentificationFlowPreview(exerciseId: "identification.animals")
}
