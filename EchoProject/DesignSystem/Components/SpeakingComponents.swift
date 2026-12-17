// SwiftUI: builds this file's views and layout.
import SwiftUI

// Shared pieces of the Speaking exercises: colours, header, controls and avatar.
extension EchoColor {
    static let speakingBody = Color(hex: 0x2B3B54)
    static let speakingStop = Color(hex: 0xF23B3B)
}

// Large title with one line of instructions under it.
struct SpeakingHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: EchoSpacing.s) {
            Text(title)
                .echoFont(.title, .bold)
                .foregroundStyle(EchoColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .echoFont(.body)
                .foregroundStyle(EchoColor.speakingBody)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}

// Which round control to show: play, pause, mic or stop.
enum SpeakingControl {
    case play, pause, microphone, stop

    var systemImage: String {
        switch self {
        case .play: "play.fill"
        case .pause: "pause.fill"
        case .microphone: "mic.fill"
        case .stop: "stop.fill"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .play: "Play"
        case .pause: "Pause"
        case .microphone: "Start recording"
        case .stop: "Stop recording"
        }
    }
}

// Big round control button under the character; tap to play, record or stop.
struct SpeakingControlButton: View {
    let control: SpeakingControl
    var label: String? = nil
    let action: () -> Void

    var body: some View {
        VStack(spacing: EchoSpacing.s) {
            Button(action: action) {
                Image(systemName: control.systemImage)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(EchoColor.textOnAccent)
                    .frame(width: 80, height: 80)
                    .background(control == .stop ? EchoColor.speakingStop : EchoColor.accentFill, in: Circle())
                    .echoShadow(.primaryButton)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(control.accessibilityLabel)

            if let label {
                Text(label)
                    .echoFont(.body, .semibold)
                    .foregroundStyle(EchoColor.speakingBody)
            }
        }
    }
}

// Smaller round button to listen again or retry.
struct SpeakingReplayButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: EchoSpacing.s) {
            Button(action: action) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(EchoColor.textPrimary)
                    .frame(width: 52, height: 52)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel(label)

            Text(label)
                .echoFont(.supporting, .semibold)
                .foregroundStyle(EchoColor.speakingBody)
        }
    }
}

// Animated bars shown while recording.
struct RecordingWaveform: View {
    var body: some View {
        Image(systemName: "waveform")
            .font(.system(size: 40, weight: .medium))
            .foregroundStyle(EchoColor.accent)
            .symbolEffect(.variableColor.iterative, options: .repeating)
            .accessibilityLabel("Recording")
    }
}

// Plays back the child's own recording, with its length.
struct RecordingReplayRow: View {
    let duration: String
    let isPlaying: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: EchoSpacing.m) {
                Image(systemName: isPlaying ? "speaker.wave.2.fill" : "play.fill")
                    .foregroundStyle(EchoColor.accent)
                Image(systemName: "waveform")
                    .font(.system(size: 28))
                    .foregroundStyle(EchoColor.accent.opacity(0.7))
                    .frame(maxWidth: .infinity)
                Text(duration)
                    .echoFont(.caption)
                    .foregroundStyle(EchoColor.textSecondary)
            }
            .padding(.horizontal, EchoSpacing.l)
            .frame(height: 56)
            .background(.white, in: Capsule())
            .echoShadow(.card)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Play your recording")
    }
}

// The character picture in a circle.
struct SpeakingAvatar: View {
    let imageName: String
    var size: CGFloat = 200

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(.circle)
            .overlay(Circle().stroke(.white, lineWidth: size * 0.03))
            .accessibilityHidden(true)
    }
}

// Clear glass secondary button, same size as the primary button.
struct SpeakingSecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .echoFont(.body, .semibold)
            .foregroundStyle(EchoColor.textPrimary)
            .frame(maxWidth: EchoSize.buttonWidth, minHeight: EchoSize.buttonHeight)
            .contentShape(Capsule())
            .glassEffect(.regular.interactive(), in: .capsule)
            .opacity(isEnabled ? 1 : 0.5)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

extension ButtonStyle where Self == SpeakingSecondaryButtonStyle {
    static var speakingSecondary: SpeakingSecondaryButtonStyle { .init() }
}
