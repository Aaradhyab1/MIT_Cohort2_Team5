// SwiftUI: builds this file's views and layout.
import SwiftUI

// Vertical timeline of every level in the track.
struct PathTimelineCard: View {
    let steps: [ProgressPathStep]
    let tint: Color

    var body: some View {
        ProgressPlainCard {
            VStack(spacing: 0) {
                ForEach(steps) { step in
                    PathStepRow(step: step, tint: tint, isLast: step.id == steps.last?.id)
                }
            }
        }
    }
}
