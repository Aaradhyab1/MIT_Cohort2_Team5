import SwiftUI

/// Listening tab home: greeting, Today's practice, this level's categories,
/// games to replay, and the next level (locked).
/// Figma: Precoding_FINAL › 03 v3 · Home › Home · Listening.
struct ListeningHomeView: View {
    @State private var vm: ListeningHomeViewModel
    @State private var isDemoSwitcherShown = false

    init(vm: ListeningHomeViewModel) {
        _vm = State(initialValue: vm)
    }

    private func showDemoSwitcher() {
#if DEBUG
        isDemoSwitcherShown = true
#endif
    }

    var body: some View {
        ScrollView {
            VStack(spacing: EchoSpacing.section) {
                HomeGreetingRow(greeting: vm.greeting, onProfile: vm.didTapProfile,
                                onProfileDoubleTap: showDemoSwitcher)
                    .padding(.horizontal, EchoSpacing.screenHorizontal)

                if let card = vm.suggestionCard {
                    LevelSuggestionCardView(card: card, onAccept: vm.didAcceptSuggestion,
                                            onDecline: vm.didDeclineSuggestion)
                        .padding(.horizontal, EchoSpacing.screenHorizontal)
                        .transition(.opacity)
                }

                if let practice = vm.todaysPractice {
                    TodayPracticeCard(practice: practice, onStart: vm.didTapStart) {
                        EchoHeroArt()
                    }
                    .padding(.horizontal, EchoSpacing.screenHorizontal)
                }

                VStack(spacing: EchoSpacing.m) {
                    EchoSectionHeader(
                        title: vm.levelTitle,
                        subtitle: vm.levelSubtitle,
                        actionTitle: "See all",
                        action: vm.didTapSeeAll
                    )
                    CategoryTilesRow(groups: vm.categories, onSelect: vm.didTapGroup)
                }
                .padding(.horizontal, EchoSpacing.screenHorizontal)

                if !vm.reviewCards.isEmpty {
                    VStack(spacing: EchoSpacing.m) {
                        EchoSectionHeader(title: vm.reviewTitle, subtitle: vm.reviewSubtitle)
                            .padding(.horizontal, EchoSpacing.screenHorizontal)
                        ReviewCarousel(groups: vm.reviewCards, onSelect: vm.didTapGroup)
                    }
                }

                if let upNext = vm.upNext {
                    Button(action: vm.didTapUpNext) {
                        EchoLockedCard(eyebrow: upNext.eyebrow, title: upNext.title,
                                       detail: upNext.detail, imageName: upNext.imageName)
                            .contentShape(.rect(cornerRadius: EchoRadius.cardLarge))
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Opens a preview of this level")
                    .padding(.horizontal, EchoSpacing.screenHorizontal)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, EchoSpacing.xxl)
        }
        .echoScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .animation(.default, value: vm.suggestionCard)
#if DEBUG
        // Hidden demo switcher: double-tap the profile button. TODO: move somewhere final.
        .confirmationDialog("Demo child", isPresented: $isDemoSwitcherShown) {
            ForEach(vm.demoProfiles) { demo in
                Button(demo.displayName) { vm.switchDemo(to: demo) }
            }
        }
#endif
        .onAppear(perform: vm.refresh)
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: true)
    return NavigationStack {
        ListeningHomeView(vm: container.makeListeningHomeViewModel())
    }
    .environment(container)
    .environment(container.router)
}
