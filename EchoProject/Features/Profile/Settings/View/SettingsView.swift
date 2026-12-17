// SwiftUI: builds this file's views and layout.
import SwiftUI
// UIKit: for UIApplication (opening Settings).
import UIKit

// Screen: Settings; toggles for reminders, sound and haptics, and a confirmed Reset progress.
struct SettingsView: View {
    @State private var vm: SettingsViewModel
    @Environment(\.openURL) private var openURL

    init(vm: SettingsViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EchoSpacing.xl) {
                Text("Settings")
                    .echoFont(.title, .bold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                ProfileSection(title: "Practice", footer: vm.reminderNote) {
                    ProfileToggleRow(label: "Daily reminder", isOn: $vm.dailyReminder)
                    ProfileValueRow(label: "Reminder time", value: vm.reminderTime, showsChevron: true)
                }

                ProfileSection(title: "Sound & feedback") {
                    ProfileToggleRow(label: "Sound effects", isOn: $vm.soundEffects)
                    ProfileToggleRow(label: "Background music", isOn: $vm.backgroundMusic)
                    ProfileToggleRow(label: "Haptics", isOn: $vm.haptics)
                }

                ProfileSection(title: "Privacy", footer: "Echo uses the microphone for Speaking practice.") {
                    ProfileLinkRow(label: "Microphone", value: "Manage", action: openAppSettings)
                }

                ProfileSection(title: "Help") {
                    ProfileLinkRow(label: "Help & support") {}
                    ProfileLinkRow(label: "Privacy policy") {}
                    ProfileValueRow(label: "About Echo", value: vm.version)
                }

                ProfileSection(footer: vm.resetNote) {
                    ProfileLinkRow(label: "Reset progress", labelColor: EchoColor.danger,
                                   showsChevron: false, action: vm.didTapReset)
                }
            }
            .padding(.horizontal, EchoSpacing.screenHorizontal)
            .padding(.top, EchoSpacing.s)
            .padding(.bottom, EchoSpacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .echoScreenBackground()
        .toolbar(.hidden, for: .tabBar)
        .confirmationDialog("Reset progress?", isPresented: $vm.isResetConfirmationShown, titleVisibility: .visible) {
            Button("Reset progress", role: .destructive, action: vm.didConfirmReset)
        } message: {
            Text(vm.resetMessage)
        }
    }

    private func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        SettingsView(vm: container.makeSettingsViewModel())
    }
    .environment(container)
    .environment(container.router)
}
