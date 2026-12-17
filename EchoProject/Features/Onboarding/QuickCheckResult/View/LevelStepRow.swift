// SwiftUI: builds this file's views and layout.
import SwiftUI

// Row of level steps that fill up to the recommended one.
struct LevelStepRow: View {
    let levelCount: Int
    let revealedStep: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1...max(levelCount, 1), id: \.self) { step in
                StepCircle(text: "\(step)", isReached: step <= revealedStep)
                StepConnector(isFilled: step < revealedStep)
            }
            StepCircle(text: "\u{2713}", isReached: false, isFinal: true)
        }
    }
}
