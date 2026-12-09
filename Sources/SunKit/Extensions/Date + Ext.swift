import Foundation

extension Date {
    func add(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    func toNearestMinute() -> Date {
        let interval = self.timeIntervalSinceReferenceDate
        let roundedInterval = round(interval / 60.0) * 60.0
        return Date(timeIntervalSinceReferenceDate: roundedInterval)
    }
}
