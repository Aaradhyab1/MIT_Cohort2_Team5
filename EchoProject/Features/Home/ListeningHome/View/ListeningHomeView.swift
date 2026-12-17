// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: Listening tab home; greeting, Today's practice, level suggestion, category tiles, Up next and earlier levels.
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

    // Every card calls one ViewModel action; the profile button opens the parent profile, and a long press switches demo child in debug builds.
    var body: some View {
        ScrollView {
            VStack(spacing: EchoSpacing.homeSection) {
                HomeGreetingRow(greeting: vm.greeting, onProfile: vm.didTapProfile,
                                onProfileDoubleTap: showDemoSwitcher)
                    .padding(.horizontal, EchoSpacing.screenHorizontal)


                if let practice = vm.todaysPractice {
                    TodayPracticeCard(practice: practice, onStart: vm.didTapStart) {
                        ListeningHeroArt(imageName: vm.heroImageName)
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
                    if !vm.categories.isEmpty {
                        CategoryTilesRow(groups: vm.categories, onSelect: vm.didTapGroup)
                    }
                }
                .padding(.horizontal, EchoSpacing.screenHorizontal)

                if !vm.reviewCards.isEmpty {
                    VStack(spacing: EchoSpacing.m) {
                        EchoSectionHeader(title: vm.reviewTitle, subtitle: vm.reviewSubtitle,
                                          actionTitle: "See all earlier levels", action: vm.didTapEarlierLevels)
                            .padding(.horizontal, EchoSpacing.screenHorizontal)
                        ReviewCarousel(groups: Array(vm.reviewCards.prefix(4)), onSelect: vm.didTapGroup)
                    }
                }

                if !vm.upNextLevels.isEmpty {
                    VStack(spacing: EchoSpacing.m) {
                        ForEach(vm.upNextLevels, id: \.levelId) { upNext in
                            Button { vm.didTapUpNext(upNext) } label: {
                                EchoLockedCard(eyebrow: upNext.eyebrow, title: upNext.title,
                                               detail: upNext.detail, imageName: upNext.imageName)
                                    .contentShape(.rect(cornerRadius: EchoRadius.cardLarge))
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("Opens a preview of this level")
                        }
                    }
                    .padding(.horizontal, EchoSpacing.screenHorizontal)
                    .padding(.top, vm.reviewCards.isEmpty ? EchoSpacing.s : 0)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, EchoSpacing.xxl)
        }
        .blur(radius: vm.suggestionCard == nil ? 0 : 8)
        .animation(.easeInOut(duration: 0.25), value: vm.suggestionCard == nil)
        .echoScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .alert(
            vm.suggestionCard?.title ?? "",
            isPresented: Binding(get: { vm.suggestionCard != nil }, set: { _ in }),
            presenting: vm.suggestionCard
        ) { card in
            Button(card.acceptTitle, action: vm.didAcceptSuggestion)
            Button(card.declineTitle, role: .cancel, action: vm.didDeclineSuggestion)
        } message: { card in
            Text(card.message)
        }
#if DEBUG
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
