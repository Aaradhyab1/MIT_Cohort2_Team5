// SwiftUI: builds this file's views and layout.
import SwiftUI

// The friend on its path with two stops; it moves forward only after a good try.
struct SoundPathView: View {
    let stops: [PathStop]
    let progress: Double
    let travelImage: String
    let goalImage: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tagWidth: CGFloat = 0

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let friendSize = Self.friendSize(in: size)
            let startX = Self.startX(friendSize: friendSize, width: size.width)
            let friendPoint = SoundPathCurve.point(at: progress, in: size, startX: startX)
            let goalPoint = SoundPathCurve.point(at: 1, in: size, startX: startX)

            ZStack(alignment: .topLeading) {
                SoundPathShape(startX: startX)
                    .stroke(EchoColor.ringTrack, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [8, 10]))
                SoundPathShape(startX: startX)
                    .trim(from: 0, to: progress)
                    .stroke(EchoColor.accentFill, style: StrokeStyle(lineWidth: 6, lineCap: .round))

                GoalArt(name: goalImage)
                    .frame(width: size.height * 0.5, height: size.height * 0.5)
                    .position(x: goalPoint.x + size.height * 0.12, y: goalPoint.y - size.height * 0.2)

                ForEach(Array(stops.enumerated()), id: \.offset) { index, stop in
                    let point = SoundPathCurve.point(at: Double(index + 1) / Double(stops.count + 1),
                                                     in: size, startX: startX)
                    PathStopMarker(stop: stop)
                        .position(point)
                    if stop == .tryAgain {
                        TryAgainTag()
                            .onGeometryChange(for: CGFloat.self, of: \.size.width) { tagWidth = $0 }
                            .position(x: tagCenterX(under: point.x,
                                                    clearOf: friendPoint.x + friendSize / 2,
                                                    in: size.width),
                                      y: point.y + 34)
                    }
                }
                .zIndex(1)

                EchoAssetImage(name: travelImage)
                    .frame(width: friendSize, height: friendSize)
                    .position(x: friendPoint.x,
                              y: friendPoint.y - friendSize * 0.32)
                    .zIndex(2)
            }
            .animation(reduceMotion ? nil : .spring(duration: 0.7, bounce: 0.25), value: progress)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    static func friendSize(in size: CGSize) -> CGFloat { size.height * 0.62 }

    static func startX(friendSize: CGFloat, width: CGFloat) -> Double { 0.10 }

    // Places the "Try this one again" tag under its stop without overlapping the friend.
    private func tagCenterX(under stopX: CGFloat, clearOf friendTrailing: CGFloat, in width: CGFloat) -> CGFloat {
        let half = tagWidth / 2
        let clear = friendTrailing + EchoSpacing.s + half
        return min(max(stopX, clear), width - half)
    }

    private var accessibilityText: String {
        let reached = stops.filter { $0 == .reached }.count + (progress >= 1 ? 1 : 0)
        return "\(reached) of \(stops.count + 1) stops reached"
    }
}

#Preview {
    SoundPathView(stops: [.reached, .tryAgain], progress: 1.0 / 3.0,
                  travelImage: "img_vowel_plane_travel", goalImage: "img_vowel_goal_cloud")
        .frame(height: 200)
        .padding()
        .echoExerciseBackground()
}
