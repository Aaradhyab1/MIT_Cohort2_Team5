// SwiftUI: builds this file's views and layout.
import SwiftUI

// Card with the child's name, age and hearing device.
struct ProfileChildCard: View {
    let name: String
    let details: String
    let badge: String

    var body: some View {
        HStack(spacing: EchoSpacing.l) {
            EchoAssetImage(name: "img_leo_avatar")
                .frame(width: 64, height: 64)
                .clipShape(.circle)
                .overlay { Circle().strokeBorder(.white, lineWidth: 3) }

            VStack(alignment: .leading, spacing: EchoSpacing.xs) {
                Text(name)
                    .echoFont(.title, .bold)
                    .foregroundStyle(EchoColor.textPrimary)
                if !details.isEmpty {
                    Text(details)
                        .echoFont(.supporting)
                        .foregroundStyle(EchoColor.textSecondary)
                }
                Text(badge)
                    .echoFont(.caption, .semibold)
                    .foregroundStyle(EchoColor.accent)
                    .padding(.horizontal, EchoSpacing.m)
                    .padding(.vertical, EchoSpacing.xs)
                    .background(EchoColor.pillSurfaceTinted, in: Capsule())
            }
            Spacer(minLength: 0)
        }
        .padding(EchoSpacing.l)
        .echoCard(cornerRadius: EchoRadius.cardLarge)
        .accessibilityElement(children: .combine)
    }
}
