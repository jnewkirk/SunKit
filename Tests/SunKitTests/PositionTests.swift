import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct PositionTests {
    let date = "2026-07-10T08:00:00Z".toDate()!
    let coordinates = [Constant.bend, Constant.cupertino, Constant.longyearbyen, Constant.mcMurdo]

    @Test
    func sunMatchesCurrent() {
        for coordinate in coordinates {
            let position = Solunar.position(of: .sun, at: date, coordinates: coordinate)
            let current = Solunar.current(date: date, coordinates: coordinate)

            #expect(position.azimuthAngleInDegrees == current.sunAzimuthAngleInDegrees)
            #expect(position.altitudeInDegrees == current.sunAltitudeInDegrees)
        }
    }

    @Test
    func moonMatchesCurrent() {
        for coordinate in coordinates {
            let position = Solunar.position(of: .moon, at: date, coordinates: coordinate)
            let current = Solunar.current(date: date, coordinates: coordinate)

            #expect(position.azimuthAngleInDegrees == current.moonAzimuthAngleInDegrees)
            #expect(position.altitudeInDegrees == current.moonAltitudeInDegrees)
        }
    }

    @Test
    func galacticCenterMatchesItsEvents() throws {
        let day = DateInterval(start: date, duration: 86400)
        let events = Solunar.getEvents(interval: day, coordinates: Constant.bend,
                                       events: [.galacticCenterRise, .galacticCenterTransit, .galacticCenterSet])

        #expect(events.count == 3)
        for event in events {
            let position = Solunar.position(of: .galacticCenter, at: event.date, coordinates: Constant.bend)

            #expect(position.azimuthAngleInDegrees == event.azimuthAngleInDegrees)
            #expect(position.altitudeInDegrees == event.altitudeInDegrees)
        }
    }

    @Test
    func galacticCenterTransitsDueSouthFromBend() throws {
        let day = DateInterval(start: date, duration: 86400)
        let apex = try #require(Solunar.getEvents(interval: day, coordinates: Constant.bend, events: [.galacticCenterTransit]).first)

        let position = Solunar.position(of: .galacticCenter, at: apex.date, coordinates: Constant.bend)

        #expect(abs(position.azimuthAngleInDegrees - 180) < 1)
        #expect(abs(position.altitudeInDegrees - (90 - Constant.bend.latitude - 29)) < 0.5)
    }

    @Test
    func galacticCenterStateAgreesWithItsAltitude() {
        for hour in 0..<24 {
            let moment = date.addingTimeInterval(Double(hour) * 3600)
            let position = Solunar.position(of: .galacticCenter, at: moment, coordinates: Constant.bend)
            let current = Solunar.current(date: moment, coordinates: Constant.bend)

            #expect((position.altitudeInDegrees > LunarCalculator.galacticCenterDefiningAltitude) == (current.galacticCenterState == .risen))
        }
    }

    @Test
    func measurementsAgreeWithDegrees() {
        let position = Solunar.position(of: .galacticCenter, at: date, coordinates: Constant.bend)

        #expect(position.azimuth == Measurement(value: position.azimuthAngleInDegrees, unit: UnitAngle.degrees))
        #expect(position.altitude == Measurement(value: position.altitudeInDegrees, unit: UnitAngle.degrees))
    }

    @Test
    func azimuthIsNorthBased() {
        for body in [CelestialBody.sun, .moon, .galacticCenter] {
            for hour in 0..<24 {
                let position = Solunar.position(of: body, at: date.addingTimeInterval(Double(hour) * 3600), coordinates: Constant.bend)

                #expect(position.azimuthAngleInDegrees >= 0 && position.azimuthAngleInDegrees < 360)
                #expect(position.altitudeInDegrees >= -90 && position.altitudeInDegrees <= 90)
            }
        }
    }
}
