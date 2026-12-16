import Foundation

/// Progress tab built from the real session history (via `ProgressEngine`), so it changes
/// with every game and differs per child. Speaking still uses the mock until it has data.
@MainActor
final class SessionProgressReportService: ProgressReportService {
    private let content: any ContentRepository
    private let progress: any ProgressRepository
    private let profile: any ProfileRepository
    private let engine: any ProgressEngine
    private let mock = MockProgressReportService()
    private let now: () -> Date

    init(content: any ContentRepository, progress: any ProgressRepository,
         profile: any ProfileRepository, engine: any ProgressEngine,
         now: @escaping () -> Date = Date.init) {
        self.content = content
        self.progress = progress
        self.profile = profile
        self.engine = engine
        self.now = now
    }

    func speaking() async throws -> SpeakingProgressReport { try await mock.speaking() }

    func overview() async throws -> ProgressOverviewReport {
        let base = try await mock.overview()
        let listening = try await self.listening()
        let sessions = listeningSessions()
        let acquired = listening.skills.filter { $0.stage == .gotIt }.count
        let paths = base.paths.map { path -> ProgressPathSummary in
            guard path.track == .listening else { return path }
            return ProgressPathSummary(track: .listening, level: listening.level, stats: [
                ProgressPathStat(value: Self.percent(listening.weeklyAccuracy), label: "Accuracy"),
                ProgressPathStat(value: "\(sessions.count)", label: "Games played"),
                ProgressPathStat(value: "\(acquired)", label: "Skills mastered")
            ])
        }
        let week = ProgressWeekSummary(streakDays: progress.streakDays(),
                                       sessions: sessions.count, days: base.week.days)
        return ProgressOverviewReport(week: week, paths: paths)
    }

    func listening() async throws -> ListeningProgressReport {
        let base = try await mock.listening()
        let levels = content.levels(for: .listening).sorted { $0.order < $1.order }
        let currentOrder = profile.currentProfile()?.recommendedLevel ?? 1
        let current = levels.first { $0.order == currentOrder } ?? levels.first
        let currentScore = current.flatMap { engine.skillState(forLevel: $0.id)?.score } ?? 0

        // One skill row per level played so far: Detection, Differentiation, Identification…
        let accents: [ProgressAccent] = [.blue, .purple, .orange, .green]
        let symbols = ["ear", "square.on.square", "text.bubble", "book"]
        let skills: [ProgressSkill] = levels.enumerated().compactMap { index, level in
            guard let state = engine.skillState(forLevel: level.id) else { return nil }
            return ProgressSkill(id: level.id, name: ListeningLevelCopy.title(forLevel: level.order),
                                 symbol: symbols[index % symbols.count],
                                 accent: accents[index % accents.count], score: state.score)
        }

        let path = levels.map { level -> ProgressPathStep in
            let title = ListeningLevelCopy.title(forLevel: level.order)
            if level.order < currentOrder { return ProgressPathStep(number: level.order, title: title, detail: nil, state: .done(note: "Done")) }
            if level.order == currentOrder {
                return ProgressPathStep(number: level.order, title: title, detail: nil,
                                        state: .current(completion: currentScore, note: Self.percent(currentScore)))
            }
            return ProgressPathStep(number: level.order, title: title, detail: nil,
                                    state: .upcoming(note: level.order == currentOrder + 1 ? "Up next" : "Later"))
        }

        let (thisWeek, lastWeek, daily) = weekly()
        let name = profile.currentProfile()?.name ?? "They"
        let footnote: String
        switch engine.suggestion(forLevelOrder: currentOrder,
                                  since: profile.currentProfile()?.levelStartedAt) {
        case .stepDown(let from, let to)?:
            footnote = "Level \(from) has felt tricky lately. A few days on Level \(to) can help \(name) feel confident again."
        case .stepUp(_, let to)?:
            footnote = "\(name) is ready to try Level \(to)!"
        case nil:
            footnote = base.footnote
        }

        return ListeningProgressReport(
            subtitle: base.subtitle,
            level: ProgressLevel(name: current.map { ListeningLevelCopy.title(forLevel: $0.order) } ?? "",
                                 detail: ListeningLevelCopy.subtitle(forLevel: currentOrder),
                                 number: currentOrder, total: levels.count, completion: currentScore),
            weeklyAccuracy: thisWeek,
            accuracyChange: thisWeek - lastWeek,
            dailyAccuracy: daily,
            skills: skills,
            path: path,
            footnote: footnote
        )
    }

    // MARK: - Private

    private func listeningSessions() -> [SessionRecord] {
        let ids = Set(content.levels(for: .listening).flatMap(\.exerciseIds))
        return progress.allSessions().filter { ids.contains($0.exerciseId) }
    }

    private static func accuracy(_ sessions: [SessionRecord]) -> Double? {
        let total = sessions.reduce(0) { $0 + $1.totalCount }
        guard total > 0 else { return nil }
        return Double(sessions.reduce(0) { $0 + $1.correctCount }) / Double(total)
    }

    /// This week (Mon…today) vs last week, plus Mon…Sun for the chart.
    private func weekly() -> (Double, Double, [ProgressDayValue]) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now())
        let sessions = listeningSessions()
        func range(_ from: Int, _ to: Int) -> [SessionRecord] {
            sessions.filter {
                let d = cal.dateComponents([.day], from: cal.startOfDay(for: $0.startedAt), to: today).day ?? 0
                return d >= from && d < to
            }
        }
        let letters = ["M", "T", "W", "T", "F", "S", "S"]
        let names = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
        let todayIndex = (cal.component(.weekday, from: today) + 5) % 7   // Monday = 0

        // Same days as the chart: Monday up to today. Last week = the 7 days before Monday.
        let thisWeek = Self.accuracy(range(0, todayIndex + 1)) ?? 0
        let lastWeek = Self.accuracy(range(todayIndex + 1, todayIndex + 8)) ?? thisWeek
        let daily = (0..<7).map { index -> ProgressDayValue in
            let day = cal.date(byAdding: .day, value: index - todayIndex, to: today) ?? today
            let value = index <= todayIndex
                ? Self.accuracy(sessions.filter { cal.isDate($0.startedAt, inSameDayAs: day) })
                : nil
            return ProgressDayValue(id: index, letter: letters[index], name: names[index],
                                    value: value, isToday: index == todayIndex)
        }
        return (thisWeek, lastWeek, daily)
    }

    private static func percent(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }
}
