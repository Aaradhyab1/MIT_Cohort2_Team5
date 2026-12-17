// SwiftUI: builds this file's views and layout.
import SwiftUI

// One numbered step circle, reached or pending.
struct StepCircle: View {
    let text: String
    let isReached: Bool
    var isFinal = false

    var body: some View {
        Text(text)
            .echoFont(.supporting, .semibold)
            .foregroundStyle(isFinal ? EchoColor.stepDoneText : isReached ? EchoColor.stepReachedText : EchoColor.stepPendingText)
            .frame(width: 28, height: 28)
            .background(isFinal ? EchoColor.stepDone : isReached ? EchoColor.stepReached : EchoColor.stepPending, in: Circle())
    }
}
