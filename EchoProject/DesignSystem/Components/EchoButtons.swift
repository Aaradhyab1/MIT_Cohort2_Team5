// SwiftUI: builds this file's views and layout.
import SwiftUI

// Main call-to-action style: blue capsule, same size on every screen, dims when disabled.
struct EchoPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .echoFont(.body, .semibold)
            .foregroundStyle(EchoColor.textOnAccent)
            .frame(maxWidth: EchoSize.buttonWidth, minHeight: EchoSize.buttonHeight)
            .background(EchoColor.accentFill, in: Capsule())
            .echoShadow(isEnabled ? .primaryButton : .none)
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == EchoPrimaryButtonStyle {
    static var echoPrimary: EchoPrimaryButtonStyle { .init() }
}

// Blue Liquid Glass version of the main button for exercise and result screens.
struct EchoGlassProminentButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .echoFont(.body, .semibold)
            .foregroundStyle(EchoColor.textOnAccent)
            .frame(maxWidth: EchoSize.buttonWidth, minHeight: EchoSize.buttonHeight)
            .contentShape(Capsule())
            .glassEffect(.regular.tint(EchoColor.accent).interactive(), in: .capsule)
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == EchoGlassProminentButtonStyle {
    static var echoGlassProminent: EchoGlassProminentButtonStyle { .init() }
}

extension ButtonStyle where Self == SpeakingSecondaryButtonStyle {
    static var echoGlass: SpeakingSecondaryButtonStyle { .init() }
}

// Pins a screen's main buttons at the bottom, the same distance above the home indicator everywhere.
extension View {
    func echoBottomActions<Actions: View>(@ViewBuilder _ actions: () -> Actions) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: EchoSpacing.buttonStack) {
                actions()
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, EchoSpacing.screenHorizontal)
            .padding(.top, EchoSpacing.m)
            .padding(.bottom, EchoSpacing.bottomAction)
        }
    }
}

// Round glass icon button, e.g. the custom back button.
struct EchoIconButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 20))
                .foregroundStyle(.black)
                .frame(width: 44, height: 44)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel(accessibilityLabel)
    }
}
