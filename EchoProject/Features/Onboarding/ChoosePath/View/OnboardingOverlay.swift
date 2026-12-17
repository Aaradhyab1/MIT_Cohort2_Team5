// SwiftUI: builds this file's views and layout.
import SwiftUI

// Dimmed backdrop and sheet used by the onboarding overlays; tapping outside closes it.
struct OnboardingOverlay<Content: View>: View {
    let title: String
    let subtitle: String
    let onClose: () -> Void
    var pinnedToTop: Bool = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)

        ZStack {
            Button(action: onClose) {
                EchoColor.scrim
            }
            .buttonStyle(.plain)
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .echoFont(.heading, .bold)
                            .foregroundStyle(EchoColor.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                        Text(subtitle)
                            .echoFont(.supporting)
                            .foregroundStyle(EchoColor.textSecondary)
                    }
                    Spacer(minLength: EchoSpacing.s)
                    Button("Close", systemImage: "xmark", action: onClose)
                        .labelStyle(.iconOnly)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(EchoColor.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(EchoColor.overlayControl, in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                        .buttonStyle(.plain)
                        .padding(.top, -8)
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 23)
                .padding(.top, 25)

                content()
            }
            .frame(maxWidth: 354)
            .clipShape(shape)
            .background(EchoColor.overlaySheet, in: shape)
            .background(.ultraThinMaterial, in: shape)
            .overlay(shape.stroke(.white.opacity(0.95), lineWidth: 1))
            .echoShadow(.overlaySheet)
            .padding(.horizontal, 24)
            .padding(.top, pinnedToTop ? 120 : 0)
            .frame(maxHeight: .infinity, alignment: pinnedToTop ? .top : .center)
            .accessibilityAddTraits(.isModal)
        }
    }
}
