// Foundation: for Date and Calendar.
import Foundation

// "Good morning, Aarav" based on the time of day.
enum Greeting {
    static func text(for date: Date, calendar: Calendar = .current) -> String {
        switch calendar.component(.hour, from: date) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
    }
}
