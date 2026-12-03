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
            EchoIconButton(systemImage: "person.fill", accessibilityLabel: "Profile", action: onProfile)
                .simultaneousGesture(TapGesture(count: 2).onEnded { onProfileDoubleTap?() })
        }
    }
}
