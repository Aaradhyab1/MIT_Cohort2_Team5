// Foundation: for Date, UUID, Calendar, DateComponents and Locale.
import Foundation
// Observation: @Observable, so SwiftUI redraws whenever this ViewModel's state changes.
import Observation

// Holds the two dates being picked and saves them to the child's profile before Choose your path.
@Observable
@MainActor
final class ChildProfileViewModel {
    enum DateField: String, Identifiable {
        case dateOfBirth
        case activationDate
        var id: String { rawValue }
    }

    private(set) var dateOfBirth: Date?
    private(set) var activationDate: Date?

    var editingField: DateField?
    var draftDate = Date()

    private let router: AppRouter
    private let profile: any ProfileRepository
    private let today: () -> Date

    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MM/dd/yyyy"
        return formatter
    }()

    private static let monthYearFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MM/yyyy"
        return formatter
    }()

    func placeholder(for field: DateField) -> String {
        field == .activationDate ? "mm/yyyy" : "mm/dd/yyyy"
    }

    var isMonthYearOnly: Bool { editingField == .activationDate }

    var draftYears: [Int] {
        let cal = Calendar.current
        let last = cal.component(.year, from: today())
        let first = dateOfBirth.map { cal.component(.year, from: $0) } ?? last - 20
        return Array(first...last)
    }

    func setDraft(month: Int, year: Int) {
        let cal = Calendar.current
        let date = cal.date(from: DateComponents(year: year, month: month, day: 1)) ?? draftDate
        draftDate = min(max(date, cal.startOfMonth(draftRange.lowerBound)), draftRange.upperBound)
    }

    init(router: AppRouter, profile: any ProfileRepository, today: @escaping () -> Date = Date.init) {
        self.router = router
        self.profile = profile
        self.today = today
        let saved = profile.currentProfile()
        dateOfBirth = saved?.dateOfBirth
        activationDate = saved?.activationDate
    }

    func text(for field: DateField) -> String? {
        date(for: field).map {
            field == .activationDate ? Self.monthYearFormatter.string(from: $0) : Self.formatter.string(from: $0)
        }
    }

    var editingTitle: String {
        switch editingField {
        case .dateOfBirth: "Date of birth"
        case .activationDate: "Activation date"
        case nil: ""
        }
    }

    var draftRange: ClosedRange<Date> {
        let lowest = editingField == .activationDate ? (dateOfBirth ?? .distantPast) : .distantPast
        return lowest...today()
    }

    func didTapField(_ field: DateField) {
        draftDate = date(for: field) ?? defaultDate(for: field)
        editingField = field
    }

    func didConfirmDate() {
        switch editingField {
        case .dateOfBirth:
            dateOfBirth = draftDate
            if let activation = activationDate, activation < draftDate {
                activationDate = nil
            }
        case .activationDate:
            activationDate = draftDate
        case nil:
            break
        }
        editingField = nil
    }

    func didClearDate() {
        switch editingField {
        case .dateOfBirth: dateOfBirth = nil
        case .activationDate: activationDate = nil
        case nil: break
        }
        editingField = nil
    }

    // Saves the dates (used later for hearing age) and moves on; Skip moves on without saving.
    func didTapContinue() {
        let saved = profile.currentProfile()
        profile.save(ChildProfile(
            id: saved?.id ?? UUID(),
            name: nil,
            dateOfBirth: dateOfBirth,
            hearingDevice: saved?.hearingDevice,
            activationDate: activationDate,
            recommendedLevel: saved?.recommendedLevel ?? 1,
            onboardingCompleted: saved?.onboardingCompleted ?? false
        ))
        router.go(.choosePath)
    }

    func didTapSkip() {
        router.go(.choosePath)
    }

    private func date(for field: DateField) -> Date? {
        switch field {
        case .dateOfBirth: dateOfBirth
        case .activationDate: activationDate
        }
    }

    private func defaultDate(for field: DateField) -> Date {
        switch field {
        case .dateOfBirth: Calendar.current.date(byAdding: .year, value: -3, to: today()) ?? today()
        case .activationDate: today()
        }
    }
}

private extension Calendar {
    func startOfMonth(_ date: Date) -> Date {
        self.date(from: dateComponents([.year, .month], from: date)) ?? date
    }
}
