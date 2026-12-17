// SwiftUI: builds this file's views and layout.
import SwiftUI

// Greeting at the top of both homes, with the profile button.
struct HomeGreetingRow: View {
    let greeting: String
    let onProfile: () -> Void
    var onProfileDoubleTap: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: EchoSpacing.m) {
            Text(greeting)
                .echoFont(.title, .bold)
                .foregroundStyle(EchoColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let onProfileDoubleTap {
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
