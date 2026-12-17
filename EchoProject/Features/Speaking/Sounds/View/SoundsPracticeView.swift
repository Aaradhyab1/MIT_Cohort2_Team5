// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: placeholder for Sounds exercises that are not built yet, with a demo Finish button.
struct SoundsPracticeView: View {
    @State private var vm: SoundsPracticeViewModel

    init(vm: SoundsPracticeViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        PlaceholderScreen(title: vm.title, note: "Listen, then record the sound")
            .safeAreaInset(edge: .bottom) {
                Button("Finish (demo)", action: vm.didTapFinishDemo)
                    .buttonStyle(.echoPrimary)
                    .padding(.horizontal, EchoSpacing.screenHorizontal)
                    .padding(.bottom, EchoSpacing.bottomAction)
            }
            .exerciseChrome(onBack: vm.didTapBack)
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        SoundsPracticeView(vm: container.makeSoundsPracticeViewModel(exerciseId: "sounds.vowel"))
    }
    .environment(container)
    .environment(container.router)
}
