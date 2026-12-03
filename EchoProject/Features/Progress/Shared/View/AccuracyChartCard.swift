import Charts
import SwiftUI

/// "Accuracy this week": a Swift Charts line and area chart with a callout on the latest day.
struct AccuracyChartCard: View {
    let weeklyAccuracy: Double
    let change: Double
    let days: [ProgressDayValue]
    let latestDayId: Int?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRevealed = false

    private let tint = ProgressPalette.blue
    /// Bottom of the y scale: 60% normally, lowered in 20% steps when a day scored
    /// lower, so the line never drops below the axis (e.g. a child who is struggling).
    private var floor: Double {
        let lowest = scored.compactMap(\.value).min() ?? 0.6
        return min(0.6, max(0, (lowest * 5).rounded(.down) / 5))
    }

    /// Grid lines every 20% from the floor up to 100%.
    private var yMarks: [Double] {
        Array(stride(from: floor, through: 1.0001, by: 0.2))
    }
    /// Top of the y scale, a little above 100%, so the latest-day callout has room.
    private let headroom = 1.12

    var body: some View {
        ProgressPlainCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Accuracy this week")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ProgressPalette.textSecondary)
                        Text(weeklyAccuracy, format: .percent.precision(.fractionLength(0)))
                            .font(.largeTitle.bold())
                            .foregroundStyle(ProgressPalette.textPrimary)
                    }
                    .accessibilityElement(children: .combine)
                    Spacer(minLength: 8)
                    TrendChip(change: change)
                }

                chart
                    .frame(height: 150)
            }
        }
        .onAppear {
            if reduceMotion {
                isRevealed = true
            } else {
                withAnimation(.easeOut(duration: 0.6)) { isRevealed = true }
            }
        }
    }

    private var scored: [ProgressDayValue] {
        days.filter { $0.value != nil }
    }

    private func shown(_ value: Double) -> Double {
        isRevealed ? value : floor
    }

    private var chart: some View {
        Chart {
            ForEach(scored) { day in
                let value = shown(day.value ?? floor)

                AreaMark(
                    x: .value("Day", Double(day.id)),
                    yStart: .value("Floor", floor),
                    yEnd: .value("Accuracy", value)
                )
                .foregroundStyle(
                    LinearGradient(colors: [tint.opacity(0.28), tint.opacity(0.02)], startPoint: .top, endPoint: .bottom)
                )

                LineMark(x: .value("Day", Double(day.id)), y: .value("Accuracy", value))
                    .foregroundStyle(tint)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                PointMark(x: .value("Day", Double(day.id)), y: .value("Accuracy", value))
                    .symbol {
                        let isLatest = day.id == latestDayId
                        Circle()
                            .fill(isLatest ? tint : .white)
                            .strokeBorder(isLatest ? .white : tint, lineWidth: isLatest ? 3 : 2.5)
                            .frame(width: isLatest ? 14 : 9, height: isLatest ? 14 : 9)
                    }
                    // Keep the callout inside the chart so it never runs into the axis labels.
                    .annotation(position: .top, spacing: 6,
                                overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        if day.id == latestDayId, let accuracy = day.value {
                            Text(accuracy, format: .percent.precision(.fractionLength(0)))
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(tint, in: .capsule)
                                .opacity(isRevealed ? 1 : 0)
                        }
                    }
                    .accessibilityLabel(day.name)
                    .accessibilityValue(Text(day.value ?? 0, format: .percent.precision(.fractionLength(0))))
            }
        }
        .chartXScale(domain: -0.5...(Double(days.count) - 0.5))
        // Headroom above 100% so a high latest value leaves room for its callout.
        .chartYScale(domain: floor...headroom)
        .chartXAxis {
            AxisMarks(values: days.map { Double($0.id) }) { value in
                if let position = value.as(Double.self), let day = days.first(where: { Double($0.id) == position }) {
                    AxisValueLabel {
                        Text(day.letter)
                            .font(day.isToday ? .footnote.weight(.semibold) : .footnote)
                            .foregroundStyle(day.isToday ? ProgressPalette.textPrimary : ProgressPalette.textSecondary)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: yMarks) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .foregroundStyle(ProgressPalette.divider)
                AxisValueLabel {
                    if let percent = value.as(Double.self) {
                        Text(percent, format: .percent.precision(.fractionLength(0)))
                            .font(.footnote)
                            .foregroundStyle(ProgressPalette.textSecondary)
                    }
                }
            }
        }
    }
}
