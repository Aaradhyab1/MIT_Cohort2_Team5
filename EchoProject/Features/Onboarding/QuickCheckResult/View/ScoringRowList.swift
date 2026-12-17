// SwiftUI: builds this file's views and layout.
import SwiftUI

// A list of scoring rows with dividers.
struct ScoringRowList: View {
    enum Emphasis {
        case label
        case value
    }

    let rows: [ScoringRow]
    let emphasis: Emphasis

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows) { row in
                HStack {
                    Text(row.label)
                        .echoFont(.caption, emphasis == .label ? .semibold : .regular)
                        .foregroundStyle(EchoColor.textPrimary)
                    Spacer()
                    Text(row.value)
                        .echoFont(.caption, emphasis == .value ? .semibold : .regular)
                        .foregroundStyle(emphasis == .value ? EchoColor.accent : EchoColor.textSecondary)
                }
                .frame(minHeight: 44)
                .accessibilityElement(children: .combine)

                if row.id != rows.last?.id {
                    Rectangle()
                        .fill(EchoColor.sheetDivider)
                        .frame(height: 1)
                }
            }
        }
    }
}
