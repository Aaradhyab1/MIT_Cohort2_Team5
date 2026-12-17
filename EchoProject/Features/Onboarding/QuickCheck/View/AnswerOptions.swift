// SwiftUI: builds this file's views and layout.
import SwiftUI

// The answer buttons for a question.
struct AnswerOptions: View {
    let options: [QuickCheckAnswer]
    let selected: QuickCheckAnswer?
    let label: (QuickCheckAnswer) -> String
    let onSelect: (QuickCheckAnswer) -> Void

    var body: some View {
        HStack(spacing: EchoSpacing.s) {
            ForEach(options, id: \.self) { option in
                Button(label(option)) {
                    onSelect(option)
                }
                .buttonStyle(AnswerOptionButtonStyle(isSelected: option == selected))
                .accessibilityAddTraits(option == selected ? .isSelected : [])
            }
        }
    }
}
