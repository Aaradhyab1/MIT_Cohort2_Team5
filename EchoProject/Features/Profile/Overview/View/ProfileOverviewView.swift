import SwiftUI

/// Parent-facing Profile screen (Figma: 15 · Profile & Settings › Profile / Overview).
struct ProfileOverviewView: View {
    @State private var vm: ProfileOverviewViewModel

    init(vm: ProfileOverviewViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EchoSpacing.xl) {
                Text("Profile")
                    .echoFont(.title, .bold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                ProfileChildCard(name: vm.name, details: vm.details, badge: vm.badge)

                ProfileSection(title: vm.aboutTitle) {
                    ForEach(vm.aboutRows) { row in
                        ProfileValueRow(label: row.label, value: row.value)
                    }
                }

                ProfileSection(title: "Learning") {
                    ForEach(vm.learningRows) { row in
                        ProfileValueRow(label: row.label, value: row.value)
                    }
                }

                ProfileSection {
                    ProfileLinkRow(label: "Settings", action: vm.didTapSettings)
                    // TODO: Help & support and About Echo pages aren't designed yet.
                    ProfileLinkRow(label: "Help & support") {}
                    ProfileLinkRow(label: "About Echo") {}
                }
            }
            .padding(.horizontal, EchoSpacing.screenHorizontal)
            .padding(.top, EchoSpacing.s)
            .padding(.bottom, EchoSpacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .echoScreenBackground()
        .toolbar(.hidden, for: .tabBar)
        .onAppear(perform: vm.refresh)
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        ProfileOverviewView(vm: container.makeProfileOverviewViewModel())
    }
    .environment(container)
    .environment(container.router)
}
