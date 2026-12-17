// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: earlier levels as expandable sections, to replay any past exercise.
struct EarlierLevelsView: View {
    @State private var vm: EarlierLevelsViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(vm: EarlierLevelsViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            EchoIconButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: vm.didTapBack)
                .padding(.top, EchoSpacing.m)

            Text(vm.title)
                .echoFont(.title, .bold)
                .foregroundStyle(EchoColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 26)

            ScrollView {
                VStack(spacing: EchoSpacing.m) {
                    ForEach(vm.sections) { section in
                        sectionView(section)
                    }
                }
                .padding(.top, EchoSpacing.l)
                .padding(.bottom, EchoSpacing.section)
            }
            .scrollIndicators(.hidden)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .echoScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }

    private func sectionView(_ section: EarlierLevelsViewModel.Section) -> some View {
        let isOpen = vm.isExpanded(section)
        return VStack(spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { vm.didTapSection(section) }
            } label: {
                HStack {
                    Text(section.title)
                        .echoFont(.body, .semibold)
                        .foregroundStyle(EchoColor.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(EchoColor.textSecondary)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .padding(.horizontal, EchoSpacing.l)
                .frame(minHeight: 56)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")

            if isOpen {
                VStack(spacing: EchoSpacing.s) {
                    ForEach(section.rows) { row in
                        Button { vm.didTapRow(row) } label: { rowView(row) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, EchoSpacing.s)
                .padding(.bottom, EchoSpacing.s)
                .transition(.opacity)
            }
        }
        .echoCard()
    }

    private func rowView(_ row: EarlierLevelsViewModel.Row) -> some View {
        HStack(spacing: EchoSpacing.m) {
            EchoArtwork(imageName: row.illustration, cornerRadius: EchoRadius.thumbnailSmall)
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.title)
                    .echoFont(.supporting, .semibold)
                    .foregroundStyle(EchoColor.textPrimary)
                Text(row.summary)
                    .echoFont(.caption)
                    .foregroundStyle(EchoColor.textSecondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(EchoColor.textSecondary)
                .accessibilityHidden(true)
        }
        .padding(EchoSpacing.s)
        .background(.white.opacity(0.6), in: .rect(cornerRadius: EchoRadius.thumbnail))
        .contentShape(.rect)
    }
}
