import SwiftUI

/// Level 4 "Sound Comprehension" screen: a 2 × 2 grid of categories on the same soft
/// gradient as the Stories list it leads to. Opened from the "Up next · Level 4" card on Listening home.
struct ComprehensionHubView: View {
    @State private var vm: ComprehensionHubViewModel

    private let columns = [
        GridItem(.flexible(), spacing: EchoSpacing.l),
        GridItem(.flexible(), spacing: EchoSpacing.l),
    ]

    init(vm: ComprehensionHubViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EchoSpacing.xl) {
                Text(vm.title)
                    .echoFont(.title, .bold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                LazyVGrid(columns: columns, spacing: EchoSpacing.l) {
                    ForEach(vm.categories) { category in
                        ComprehensionCategoryCard(category: category) { vm.didTap(category) }
                    }
                }
            }
            .padding(.horizontal, EchoSpacing.screenHorizontal)
            .padding(.top, EchoSpacing.l)
            .padding(.bottom, EchoSpacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .echoScreenBackground()       // same soft gradient as the Stories list
        .exerciseChrome(onBack: vm.didTapBack)
        .onAppear { vm.load() }
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        ComprehensionHubView(vm: container.makeComprehensionHubViewModel())
    }
    .environment(container)
    .environment(container.router)
}
