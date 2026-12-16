import SwiftUI

/// "Good morning" with the profile button on the right. Top of both home tabs.
struct HomeGreetingRow: View {
    let greeting: String
    let onProfile: () -> Void
    /// Temporary: double-tap the profile button (used for the demo switcher).
    var onProfileDoubleTap: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: EchoSpacing.m) {
            Text(greeting)
                .echoFont(.title, .bold)
                .foregroundStyle(EchoColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let onProfileDoubleTap {
                // One tap opens Profile; a double tap opens the demo switcher only.
                // The double tap is checked first, so it never also opens Profile.
                profileIcon
                    .gesture(
                        TapGesture(count: 2).onEnded { onProfileDoubleTap() }
                            .exclusively(before: TapGesture().onEnded { onProfile() })
                    )
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction(.default) { onProfile() }
            } else {
                EchoIconButton(systemImage: "person.fill", accessibilityLabel: "Profile", action: onProfile)
            }
        }
    }

    /// Same look as `EchoIconButton`, for the tap-or-double-tap case above.
    private var profileIcon: some View {
        Image(systemName: "person.fill")
            .font(.system(size: 20))
            .foregroundStyle(.black)
            .frame(width: 44, height: 44)
            .contentShape(.circle)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Profile")
    }
}
