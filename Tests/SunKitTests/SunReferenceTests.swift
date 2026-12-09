import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct SunReferenceTests {
    let reference = SunReference.load()
    let tolerance: TimeInterval = 40

    func difference(for entry: SunReference) -> TimeInterval? {
        let window = DateInterval(start: entry.date.addingTimeInterval(-600), duration: 1200)
        var closest: TimeInterval?
        for event in Solunar.getEvents(interval: window, coordinates: entry.coordinate, events: [entry.kind]) {
            let difference = event.date.timeIntervalSince(entry.date)
            if let current = closest, abs(current) <= abs(difference) {
                continue
            }
            closest = difference
        }
        return closest
    }

    @Test
    func referenceCoversEveryPlaceAndSunKind() {
        var places: Set<String> = []
        var kinds: Set<SolunarEventKind> = []
        for entry in reference {
            places.insert(entry.place)
            kinds.insert(entry.kind)
        }

        #expect(reference.count == 226)
        #expect(places == ["Bend", "Longyearbyen", "Sydney"])
        #expect(kinds == Set(SolunarEventKind.solarEvents))
    }

    @Test
    func everyReferenceEventIsWithinRoundingOfSunKit() {
        for entry in reference {
            guard let difference = difference(for: entry) else {
                Issue.record("\(entry.kind) at \(entry.date) at \(entry.place): no event within ten minutes")
                continue
            }
            #expect(abs(difference) <= tolerance, "\(entry.kind) at \(entry.date) at \(entry.place): \(difference) s")
        }
    }

    @Test
    func differencesAverageOut() {
        var total = 0.0
        var count = 0.0
        for entry in reference {
            guard let difference = difference(for: entry) else { continue }
            total += difference
            count += 1
        }

        #expect(count > 0)
        #expect(abs(total / count) < 5, "mean \(total / count) s")
    }

    @Test
    func sunKitHasNoEventWithoutAReference() {
        var days: Set<String> = []
        for entry in reference {
            let start = entry.date.utcDay.start
            let key = "\(entry.place) \(start)"
            guard days.insert(key).inserted else { continue }

            let interior = DateInterval(start: start.addingTimeInterval(120), end: start.addingTimeInterval(86400 - 120))
            for event in Solunar.getEvents(interval: interior, coordinates: entry.coordinate, events: SolunarEventKind.solarEvents) {
                let matched = reference.contains(where: {
                    $0.place == entry.place && $0.kind == event.kind && abs($0.date.timeIntervalSince(event.date)) <= tolerance
                })
                #expect(matched, "\(event.kind) at \(event.date) at \(entry.place) has no reference")
            }
        }
        #expect(days.count == 12)
    }
}
