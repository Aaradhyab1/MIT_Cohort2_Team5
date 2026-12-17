// Foundation: for Date and Calendar.
import Foundation
// Testing: Swift Testing's @Test and #expect for these unit tests.
import Testing
// EchoProject: @testable gives these tests access to the app's internal types.
@testable import EchoProject

// Hearing age from the device activation date.
@MainActor
struct HearingAgeTests {
    private let now = Date()
    private func monthsAgo(_ m: Int) -> Date { Calendar.current.date(byAdding: .month, value: -m, to: now)! }

    @Test func formatsAgesSimply() {
        #expect(HearingAge.text(months: 8) == "8 mo")
        #expect(HearingAge.text(months: 12) == "1 yr")
        #expect(HearingAge.text(months: 16) == "1 yr 4 mo")
        #expect(HearingAge.text(months: 60) == "5 yrs")
    }

    @Test func summaryShowsWhatIsKnown() {
        let child = ChildProfile(dateOfBirth: monthsAgo(60), activationDate: monthsAgo(16))
        #expect(HearingAge.summary(for: child, now: now) == "Age 5 yrs \u{00B7} Hearing age 1 yr 4 mo")
        #expect(HearingAge.summary(for: ChildProfile(), now: now) == nil)
    }
}
