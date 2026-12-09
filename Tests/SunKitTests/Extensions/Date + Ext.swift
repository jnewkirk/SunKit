import Foundation

extension Date {
    var utcDay: DateInterval {
        let start = Date(timeIntervalSinceReferenceDate: (timeIntervalSinceReferenceDate / 86400).rounded(.down) * 86400)
        return DateInterval(start: start, duration: 86400)
    }

    func add(days: Int) -> Date {
        addingTimeInterval(Double(days) * 86400)
    }

    func add(minutes: Int) -> Date {
        addingTimeInterval(Double(minutes) * 60)
    }

    func midnightLocal(timeZone: TimeZone) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.startOfDay(for: self)
    }
}
