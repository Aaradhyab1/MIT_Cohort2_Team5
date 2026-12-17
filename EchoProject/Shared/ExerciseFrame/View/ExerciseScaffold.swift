// SwiftUI: builds this file's views and layout.
import SwiftUI

// Reusable exercise layout: back button, centred title and subtitle, then the exercise content.
struct ExerciseScaffold<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    let onBack: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                EchoIconButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: onBack)
                Spacer()
            }

            VStack(spacing: EchoSpacing.xs) {
                Text(title)
                    .echoFont(.title, .bold)
                    .foregroundStyle(EchoColor.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .echoFont(.supporting)
                        .foregroundStyle(EchoColor.textTertiary)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.top, 19)
            .frame(height: 96, alignment: .top)
            .padding(.top, 20)

            content()
        }
        .padding(.horizontal, EchoSpacing.screenHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .echoExerciseBackground()
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }
}
