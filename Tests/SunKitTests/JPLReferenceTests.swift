import Foundation
import Testing
@testable import SunKit

struct JPLReferenceTests {
    let reference = JPLReference.load()
    let tolerance: TimeInterval = 60
    let positionTolerance = 0.03

    var kinds: [SolunarEventKind] {
        var kinds = SolunarEventKind.solarEvents
        kinds.append(contentsOf: SolunarEventKind.lunarEvents)
        kinds.append(contentsOf: SolunarEventKind.galacticEvents)
        return kinds
    }

    func difference(for entry: JPLReference) -> TimeInterval? {
        let window = DateInterval(start: entry.date.addingTimeInterval(-600), duration: 1200)
        var closest: TimeInterval?
        for event in Solunar.events(of: [entry.kind], in: window, coordinates: entry.coordinate) {
            let difference = event.date.timeIntervalSince(entry.date)
            if let current = closest, abs(current) <= abs(difference) {
                continue
            }
            closest = difference
        }
        return closest
    }

    @Test
    func referenceCoversEveryPlaceAndKind() {
        var places: Set<String> = []
        var found: Set<SolunarEventKind> = []
        for entry in reference {
            places.insert(entry.place)
            found.insert(entry.kind)
        }

        #expect(reference.count == 2041)
        #expect(places == Constant.jplReferencePlaces)
        #expect(found == Set(kinds))
    }

    @Test
    func everyReferenceEventIsWithinAMinuteOfSunKit() {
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
    func positionsAgreeWithTheReference() {
        for entry in reference {
            let position = Solunar.position(of: entry.body, at: entry.date.toNearestMinute(), coordinates: entry.coordinate)
            var azimuth = position.azimuthAngleInDegrees - entry.azimuth
            if azimuth > 180 {
                azimuth -= 360
            } else if azimuth < -180 {
                azimuth += 360
            }
            let acrossTheSky = abs(azimuth) * cos(entry.altitude * .pi / 180)
            let altitude = abs(position.altitudeInDegrees - entry.altitude)

            #expect(altitude <= positionTolerance, "\(entry.kind) at \(entry.date) at \(entry.place): altitude off by \(altitude)")
            #expect(acrossTheSky <= positionTolerance, "\(entry.kind) at \(entry.date) at \(entry.place): azimuth off by \(acrossTheSky) across the sky")
        }
    }

    @Test
    func sunKitHasNoEventWithoutAReference() {
        var days: Set<String> = []
        for entry in reference {
            let start = entry.date.utcDay.start
            let key = "\(entry.place) \(start)"
            guard days.insert(key).inserted else { continue }

            let interior = DateInterval(start: start.addingTimeInterval(120), end: start.addingTimeInterval(86400 - 120))
            for event in Solunar.events(of: kinds, in: interior, coordinates: entry.coordinate) {
                let matched = reference.contains(where: {
                    $0.place == entry.place && $0.kind == event.kind && abs($0.date.timeIntervalSince(event.date)) <= tolerance
                })
                #expect(matched, "\(event.kind) at \(event.date) at \(entry.place) has no reference")
            }
        }
        #expect(days.count == 80)
    }
}
