// SwiftUI: builds this file's views and layout.
import SwiftUI

// Speech bubble with the speaker's name, their line, and a button to hear it again.
struct ShopkeeperBubble: View {
    var speaker = "SHOPKEEPER"
    let line: String
    let onHearAgain: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: EchoSpacing.s) {
                VStack(alignment: .leading, spacing: EchoSpacing.xs) {
                    Text(speaker)
                        .echoFont(.caption, .semibold)
                        .foregroundStyle(EchoColor.textSecondary)
                    Text(line)
                        .echoFont(.body, .bold)
                        .foregroundStyle(EchoColor.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Button("Hear again", systemImage: "speaker.wave.2.fill", action: onHearAgain)
                    .labelStyle(.iconOnly)
                    .foregroundStyle(EchoColor.accent)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .padding(.leading, EchoSpacing.l)
            .padding(.vertical, EchoSpacing.m)
            .padding(.trailing, EchoSpacing.xs)
            .background(.white, in: .rect(cornerRadius: 26))
            .echoShadow(.card)

            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 22))
                .foregroundStyle(.white)
                .offset(y: -8)
                .padding(.leading, 90)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: 300, alignment: .leading)
    }
}

#Preview {
    ShopkeeperBubble(line: "Hi there! What ice cream would you like today?", onHearAgain: {})
        .padding()
        .echoExerciseBackground(.iceCreamShop)
}
