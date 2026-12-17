// Foundation: for Date and Calendar.
import Foundation

// Works out how long the child has been hearing with their device, from the activation date.
enum HearingAge {
    static let earlyListeningMonths = 6

    static func months(from start: Date?, to now: Date = Date()) -> Int? {
        guard let start else { return nil }
        let months = Calendar.current.dateComponents([.month], from: start, to: now).month ?? 0
        return max(0, months)
    }

    static func text(months: Int) -> String {
        let years = months / 12, rest = months % 12
        switch (years, rest) {
        case (0, _): return "\(rest) mo"
        case (_, 0): return "\(years) yr\(years == 1 ? "" : "s")"
        default: return "\(years) yr\(years == 1 ? "" : "s") \(rest) mo"
        }
    }

    static func summary(for child: ChildProfile?, now: Date = Date()) -> String? {
        let parts = [
            months(from: child?.dateOfBirth, to: now).map { "Age \(text(months: $0))" },
            months(from: child?.activationDate, to: now).map { "Hearing age \(text(months: $0))" }
        ].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " \u{00B7} ")
    }
}
