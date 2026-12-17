// SwiftUI: builds this file's views and layout.
import SwiftUI

// Swipeable Speaking skill cards; tapping one opens that skill's exercise list.
struct SkillCarousel: View {
    let cards: [SkillCard]
    let onSelect: (SkillCard) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: EchoSpacing.m) {
                ForEach(cards) { card in
                    EchoExerciseCard(title: card.title, meta: card.meta,
                                     imageName: card.imageName, action: { onSelect(card) })
                }
            }
            .padding(.top, EchoSpacing.xs)
            .padding(.bottom, 14)
        }
        .contentMargins(.horizontal, EchoSpacing.screenHorizontal, for: .scrollContent)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }
}
