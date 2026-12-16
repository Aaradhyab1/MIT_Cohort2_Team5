import SwiftUI

/// "Choose a starting level": a dropdown of the 4 levels, then Continue once one is picked.
/// Figma: "Overlay — Custom level / closed", "/ open" and "/ selected 1–4".
struct CustomLevelOverlay: View {
    let vm: ChoosePathViewModel

    var body: some View {
        OnboardingOverlay(
            title: "Choose a starting level",
            subtitle: "Pick the level that fits your child",
            onClose: vm.didDismissOverlay,
            pinnedToTop: true
        ) {
            VStack(spacing: EchoSpacing.s) {
                LevelDropdownField(
                    selected: vm.selectedLevel,
                    isOpen: vm.isLevelListOpen,
                    action: vm.didTapLevelField
                )

                if vm.isLevelListOpen {
                    LevelDropdownList(levels: vm.levels, onSelect: vm.didSelectLevel)
                        .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
                }

                if vm.canContinue {
                    Button("Continue", action: vm.didTapContinue)
                        .buttonStyle(.echoPrimary)
                        .padding(.top, EchoSpacing.m)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 23)
            .padding(.top, 23)
            .padding(.bottom, 28)
            .animation(.easeOut(duration: 0.2), value: vm.isLevelListOpen)
            .animation(.easeOut(duration: 0.2), value: vm.selectedLevel)
        }
    }
}
