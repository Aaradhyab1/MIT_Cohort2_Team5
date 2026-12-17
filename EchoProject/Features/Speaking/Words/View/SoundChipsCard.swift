// SwiftUI: builds this file's views and layout.
import SwiftUI

// "Hear each sound" card: one chip per sound, highlighted while it is spoken.
struct SoundChipsCard: View {
    let chips: [String]
    let hint: String
    let highlightedIndex: Int?
    let onTapChip: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: EchoSpacing.s) {
            Text("HEAR EACH SOUND")
                .echoFont(.caption, .semibold)
                .foregroundStyle(EchoColor.textSecondary)
            HStack(spacing: EchoSpacing.s) {
                ForEach(Array(chips.enumerated()), id: \.offset) { index, chip in
                    Button {
                        onTapChip(index)
                    } label: {
                        Text(chip)
                            .echoFont(.body, .semibold)
                            .foregroundStyle(EchoColor.textPrimary)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(
                                highlightedIndex == index ? EchoColor.accent.opacity(0.25) : Color.white,
                                in: .rect(cornerRadius: 10)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Sound \(chip)")
                }
            }
            Text(hint)
                .echoFont(.supporting)
                .foregroundStyle(EchoColor.speakingBody)
                .frame(maxWidth: .infinity)
        }
        .padding(EchoSpacing.m)
        .glassEffect(.regular, in: .rect(cornerRadius: EchoRadius.card))
    }
}

#Preview {
    SoundChipsCard(chips: ["S", "U", "N"], hint: "sss · uh · nnn → sun", highlightedIndex: 1, onTapChip: { _ in })
        .padding()
        .echoExerciseBackground()
}
