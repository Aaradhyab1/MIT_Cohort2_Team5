// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: first launch splash; the logo animates, then it moves on by itself or when tapped.
struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var vm: SplashViewModel

    private let artSize: CGFloat = 210

    init(vm: SplashViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 48) {
            artwork
            wordmark
        }
        .offset(y: -20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(isFadedOut ? 0 : 1)
        .contentShape(Rectangle())
        .onTapGesture(perform: vm.didTapScreen)
        .animation(animation, value: vm.phase)
        .echoScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Echo")
        .accessibilityHint("Double-tap to continue")
        .accessibilityAddTraits(.isButton)
        .task {
            await vm.didAppear(reduceMotion: reduceMotion)
        }
        .onChange(of: vm.phase) { _, newPhase in
            guard newPhase == .done else { return }
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                vm.finishHandOff()
            }
        }
    }

    private var artwork: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [.white, .white.opacity(0)], center: .center,
                                     startRadius: 0, endRadius: glowSize * 0.65))
                .frame(width: glowSize * 1.3, height: glowSize * 1.3)

            ZStack(alignment: .topLeading) {
                EchoAssetImage(name: "img_echo_art")
                    .frame(width: 372, height: 235)
                    .offset(x: -81, y: -6)

                sparkle(size: 18, color: EchoColor.Paper.sunshine)
                    .offset(x: 0, y: 33)
                sparkle(size: 12, color: EchoColor.Paper.lightBlue)
                    .offset(x: 204, y: -3)
            }
            .frame(width: artSize, height: artSize, alignment: .topLeading)
            .scaleEffect(layout == .entrance ? 0.533 : 1)
            .opacity(vm.phase == .entrance ? 0 : 1)
        }
        .frame(width: artSize, height: artSize)
        .offset(y: artOffset)
    }

    private var wordmark: some View {
        Text("Echo")
            .font(.system(size: 44, weight: .bold, design: .rounded))
            .foregroundStyle(EchoColor.textPrimary)
            .opacity(vm.phase == .entrance ? 0 : 1)
            .offset(y: wordmarkOffset)
    }

    private func sparkle(size: CGFloat, color: Color) -> some View {
        Image(systemName: "sparkle")
            .font(.system(size: size))
            .foregroundStyle(color)
            .frame(width: size, height: size)
            .opacity(layout == .lockup ? 1 : 0)
    }

    private var layout: SplashViewModel.Phase {
        if reduceMotion { return .lockup }
        switch vm.phase {
        case .entrance, .reveal: return vm.phase
        case .lockup, .handOff, .done: return .lockup
        }
    }

    private var isFadedOut: Bool {
        vm.phase == .handOff || vm.phase == .done
    }

    private var glowSize: CGFloat {
        switch layout {
        case .entrance: 140
        case .reveal: 300
        default: 320
        }
    }

    private var artOffset: CGFloat {
        switch layout {
        case .entrance: 64
        case .reveal: 0
        default: -26
        }
    }

    private var wordmarkOffset: CGFloat {
        switch layout {
        case .entrance: 28
        case .reveal: 0
        default: -26
        }
    }

    private var animation: Animation {
        switch vm.phase {
        case .handOff: .easeOut(duration: 0.35)
        case _ where reduceMotion: .easeOut(duration: 0.3)
        case .reveal: .timingCurve(0.22, 1, 0.36, 1, duration: 0.55)
        case .lockup: .timingCurve(0.22, 1, 0.36, 1, duration: 0.65)
        default: .default
        }
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: false)
    return NavigationStack {
        SplashView(vm: container.makeSplashViewModel())
    }
    .environment(container)
    .environment(container.router)
}
