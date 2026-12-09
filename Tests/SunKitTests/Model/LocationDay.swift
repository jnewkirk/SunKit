import Foundation
@testable import SunKit

struct LocationDay: Sendable {
    let locationDescriptor: LocationDescriptor
    let start: Date
    let events: [SolunarEvent]
}

extension LocationDay {
    static let all: [LocationDay] = {
        let date = "2025-03-28T00:48:00Z".toDate()!
        var days: [LocationDay] = []
        for locationDescriptor in LocationDescriptor.load() {
            let start = date.midnightLocal(timeZone: locationDescriptor.timeZone)
            let events = Solunar.events(of: SolunarEventKind.allCases, in: DateInterval(start: start, end: start.add(days: 1)), coordinates: locationDescriptor.coordinate)
            days.append(LocationDay(locationDescriptor: locationDescriptor, start: start, events: events))
        }
        return days
    }()
}
