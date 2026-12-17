// SwiftUI: builds this file's views and layout.
import SwiftUI

// The passage card with one tappable chip per word, coloured by the reading progress.
struct ReadingPassageCard: View {
    let words: [ReadingWord]
    let highlight: (ReadingWord) -> WordHighlight
    let onTapWord: (ReadingWord) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Tap any word to hear its pronunciation.")
                .echoFont(.supporting)
                .foregroundStyle(SentencesStyle.hint)
                .frame(minHeight: 32, alignment: .topLeading)

            WordFlowLayout(spacing: 2) {
                ForEach(words) { word in
                    WordChip(word: word, highlight: highlight(word)) { onTapWord(word) }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.8), in: .rect(cornerRadius: 20))
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.7)))
        .shadow(color: Color(hex: 0x0D2E1A, opacity: 0.16), radius: 12, y: 8)
    }
}

// One word chip; tapping it opens the pronunciation sheet.
private struct WordChip: View {
    let word: ReadingWord
    let highlight: WordHighlight
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(word.text)
                .echoFont(.subheading)
                .foregroundStyle(EchoColor.textPrimary)
                .padding(.horizontal, 6)
                .frame(minWidth: 44, minHeight: 44)
                .background(fill, in: .rect(cornerRadius: 6))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(word.text.trimmingCharacters(in: .punctuationCharacters))
        .accessibilityValue(accessibilityValue)
        .accessibilityHint("Hear how to say it")
    }

    private var fill: Color {
        switch highlight {
        case .none: SentencesStyle.untouched
        case .read: SentencesStyle.read
        case .incorrect: SentencesStyle.incorrect
        case .current: SentencesStyle.current
        }
    }

    private var accessibilityValue: String {
        switch highlight {
        case .none: ""
        case .read: "Said correctly"
        case .incorrect: "Try this word again"
        case .current: "Read this word now"
        }
    }
}

// Wraps word chips onto new lines like text in a book.
struct WordFlowLayout: Layout {
    var spacing: CGFloat = 2

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(subviews, width: proposal.width ?? .infinity)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(subviews, width: bounds.width) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(_ subviews: Subviews, width maxWidth: CGFloat) -> [Row] {
        var rows: [Row] = []
        var row = Row()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            if needed > maxWidth, !row.indices.isEmpty {
                rows.append(row)
                row = Row()
            }
            row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(index)
        }
        if !row.indices.isEmpty { rows.append(row) }
        return rows
    }
}

enum SentencesStyle {
    static let hint = Color(hex: 0x2563EB)
    static let read = Color(hex: 0xA3E6C1)
    static let current = Color(hex: 0xA8D4FF)
    static let untouched = Color(hex: 0xDCEBFF)
    static let incorrect = Color(hex: 0xF8C4C4)
}
