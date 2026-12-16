import Foundation

/// Age and "hearing age" (time since the aid or implant was switched on), worked out
/// from the two optional dates in the child's profile.
/// Hearing age is what auditory rehab plans around: a child switched on recently is
/// at the start of listening, whatever their age.
enum HearingAge {
    /// Under this many months of hearing, the Quick Check starts the child at Level 1.
    static let earlyListeningMonths = 6

    /// Whole months between two dates, or nil if either is missing.
    static func months(from start: Date?, to now: Date = Date()) -> Int? {
        guard let start else { return nil }
        let months = Calendar.current.dateComponents([.month], from: start, to: now).month ?? 0
        return max(0, months)
    }

    /// "5 yrs", "1 yr 4 mo", "8 mo".
    static func text(months: Int) -> String {
        let years = months / 12, rest = months % 12
        switch (years, rest) {
        case (0, _): return "\(rest) mo"
        case (_, 0): return "\(years) yr\(years == 1 ? "" : "s")"
        default: return "\(years) yr\(years == 1 ? "" : "s") \(rest) mo"
        }
    }

    /// "Age 5 yrs · Hearing age 1 yr 4 mo" (either part may be missing; nil if both are).
    static func summary(for child: ChildProfile?, now: Date = Date()) -> String? {
        let parts = [
            months(from: child?.dateOfBirth, to: now).map { "Age \(text(months: $0))" },
            months(from: child?.activationDate, to: now).map { "Hearing age \(text(months: $0))" }
        ].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " \u{00B7} ")
    }
}
