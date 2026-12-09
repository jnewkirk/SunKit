import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct MoonAltitudeTests {
    struct Reference {
        let date: String
        let azimuth: Double
        let altitude: Double
    }

    static let bendFromHorizons = [
        Reference(date: "2026-07-10T00:00:00Z", azimuth: 309.309867, altitude: -8.069771),
        Reference(date: "2026-07-10T08:00:00Z", azimuth: 52.890434, altitude: -4.566184),
        Reference(date: "2026-07-10T09:00:00Z", azimuth: 62.742582, altitude: 4.323534),
        Reference(date: "2026-07-10T12:00:00Z", azimuth: 90.417366, altitude: 34.741938),
        Reference(date: "2026-07-10T16:00:00Z", azimuth: 166.797259, altitude: 69.398747),
        Reference(date: "2026-07-10T20:00:00Z", azimuth: 263.525254, altitude: 42.738001),
        Reference(date: "2026-07-11T00:00:00Z", azimuth: 301.702374, altitude: 3.259388)
    ]

    let month = DateInterval(start: "2026-07-01T00:00:00Z".toDate()!, duration: 30 * 86400)

    @Test
    func positionMatchesHorizons() {
        for reference in Self.bendFromHorizons {
            let position = Solunar.position(of: .moon, at: reference.date.toDate()!, coordinates: Constant.bend)

            #expect(abs(position.altitudeInDegrees - reference.altitude) < 0.05, "\(reference.date): \(position.altitudeInDegrees)")
            #expect(abs(position.azimuthAngleInDegrees - reference.azimuth) < 0.05, "\(reference.date): \(position.azimuthAngleInDegrees)")
        }
    }

    @Test
    func currentAndEventsUseTheSameAltitude() throws {
        let transit = try #require(Solunar.getEvents(interval: month, coordinates: Constant.bend, events: [.moonTransit]).first)
        let position = Solunar.position(of: .moon, at: transit.date, coordinates: Constant.bend)
        let current = Solunar.current(date: transit.date, coordinates: Constant.bend)

        #expect(transit.altitudeInDegrees == position.altitudeInDegrees)
        #expect(current.moonAltitudeInDegrees == position.altitudeInDegrees)
    }

    @Test
    func definingAltitudeIsTheUpperLimbOnTheRefractedHorizon() throws {
        let altitude = try #require(SolunarEventKind.moonrise.definingAltitude)

        #expect(abs(altitude - -0.8258) < 0.0001)
        #expect(SolunarEventKind.moonset.definingAltitude == altitude)
    }

    @Test
    func moonIsAtItsDefiningAltitudeWhenItRisesAndSets() throws {
        let altitude = try #require(SolunarEventKind.moonrise.definingAltitude)
        let events = Solunar.getEvents(interval: month, coordinates: Constant.bend, events: [.moonrise, .moonset])

        #expect(events.count > 50)
        for event in events {
            #expect(abs(event.altitudeInDegrees - altitude) < 0.15, "\(event.kind) at \(event.date): \(event.altitudeInDegrees)")
        }
    }

    @Test
    func stateChangesAtMoonriseAndMoonset() {
        for coordinates in [Constant.bend, Constant.cupertino, Constant.anchorage] {
            for event in Solunar.getEvents(interval: month, coordinates: coordinates, events: [.moonrise, .moonset]) {
                let before = Solunar.current(date: event.date.addingTimeInterval(-60), coordinates: coordinates).moonState
                let after = Solunar.current(date: event.date.addingTimeInterval(60), coordinates: coordinates).moonState

                #expect(before == (event.kind == .moonrise ? .set : .risen), "\(event.kind) at \(event.date)")
                #expect(after == (event.kind == .moonrise ? .risen : .set), "\(event.kind) at \(event.date)")
            }
        }
    }
}
