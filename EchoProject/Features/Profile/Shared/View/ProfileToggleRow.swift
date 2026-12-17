// SwiftUI: builds this file's views and layout.
import SwiftUI

// Row with a switch.
struct ProfileToggleRow: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(label, isOn: $isOn)
            .echoFont(.body)
            .foregroundStyle(EchoColor.textPrimary)
            .tint(.green)
            .padding(.horizontal, EchoSpacing.l)
            .frame(minHeight: 48)
    }
}
