import Foundation

extension Date {
    func add(minutes: Int) -> Date {
        addingTimeInterval(Double(minutes) * 60)
    }

    func midnightLocal(timeZone: TimeZone) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.startOfDay(for: self)
    }
}
