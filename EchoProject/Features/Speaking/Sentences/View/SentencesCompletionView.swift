// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: result after each passage, with the accuracy ring and Try again or Next sentence.
struct SentencesCompletionView: View {
    let result: SentencesResult
    var continueTitle = "Back to home"
    let onTryAgain: () -> Void
    let onContinue: () -> Void

    private static let cardOverlap: CGFloat = 22

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var ringFill = 0.0

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                Image("img_duo_cheering")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 305, height: 172)
                    .mask {
                        LinearGradient(
                            stops: [.init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                            startPoint: .top, endPoint: .bottom
                        )
                    }
                    .accessibilityHidden(true)
                card
                    .padding(.top, 172 - Self.cardOverlap)
            }
            .padding(.top, 78 + Self.cardOverlap)

            Spacer(minLength: EchoSpacing.l)

            buttons
        }
        .padding(.bottom, EchoSpacing.bottomAction)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.9).delay(0.2)) {
                ringFill = result.fraction
            }
        }
        .sensoryFeedback(.success, trigger: ringFill) { _, _ in result.tier == .amazing }
    }

    private var card: some View {
        VStack(spacing: 4) {
            Text(result.tier.title)
                .echoFont(.title, .bold)
                .foregroundStyle(Color(hex: 0x0B1F5C))
                .accessibilityAddTraits(.isHeader)
            Text(result.tier.message)
                .echoFont(.body)
                .foregroundStyle(Color(hex: 0x1F3D59))
                .frame(minHeight: 44, alignment: .top)
            accuracyRing
                .frame(height: 131)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 12)
        .padding(.top, 16)
        .padding(.bottom, 12)
        .frame(width: 342)
        .background(Color(hex: 0xD6F2FF, opacity: 0.72), in: .rect(cornerRadius: 42))
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 42))
        .overlay(RoundedRectangle(cornerRadius: 42).strokeBorder(.white.opacity(0.7)))
        .shadow(color: Color(hex: 0x2173B2, opacity: 0.12), radius: 12, y: 8)
    }

    // Ring that fills to the real accuracy percent when the screen appears.
    private var accuracyRing: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.6), lineWidth: 16)
            Circle()
                .trim(from: 0, to: ringFill)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(result.percent)%")
                    .echoFont(.title, .bold)
                    .foregroundStyle(Color(hex: 0x0B1F5C))
                    .monospacedDigit()
                Text("Accuracy")
                    .echoFont(.supporting)
                    .foregroundStyle(Color(hex: 0x526694))
            }
        }
        .frame(width: 116, height: 116)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Accuracy \(result.percent) percent")
    }

    private var ringColor: Color {
        switch result.tier {
        case .keepTrying: Color(hex: 0xF4A261)
        case .almostThere: Color(hex: 0xF4C542)
        case .greatJob: Color(hex: 0xA3D977)
        case .amazing: Color(hex: 0x34C997)
        }
    }

    // Try again only for lower scores; the other button goes to the next passage or back home.
    private var buttons: some View {
        VStack(spacing: EchoSpacing.buttonStack) {
            if result.tier.offersTryAgain {
                Button("Try again", action: onTryAgain)
                    .buttonStyle(.echoGlassProminent)
            }
            Button(continueTitle, action: onContinue)
                .buttonStyle(.echoGlass)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview("Amazing · 95%") {
    SentencesCompletionView(result: SentencesResult(correctWords: 19, totalWords: 20), onTryAgain: {}, onContinue: {})
        .echoExerciseBackground()
}

#Preview("Great job · 75%") {
    SentencesCompletionView(result: SentencesResult(correctWords: 15, totalWords: 20), onTryAgain: {}, onContinue: {})
        .echoExerciseBackground()
}

#Preview("Almost there · 50%") {
    SentencesCompletionView(result: SentencesResult(correctWords: 10, totalWords: 20), onTryAgain: {}, onContinue: {})
        .echoExerciseBackground()
}

#Preview("Keep trying · 20%") {
    SentencesCompletionView(result: SentencesResult(correctWords: 4, totalWords: 20), onTryAgain: {}, onContinue: {})
        .echoExerciseBackground()
}
