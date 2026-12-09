import Foundation

extension Date {
    func toNearestMinute() -> Date {
        let interval = self.timeIntervalSinceReferenceDate
        let roundedInterval = round(interval / 60.0) * 60.0
        return Date(timeIntervalSinceReferenceDate: roundedInterval)
    }
}
