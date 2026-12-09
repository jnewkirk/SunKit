import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct CrossingTests {
    let week = DateInterval(start: "2026-07-10T00:00:00Z".toDate()!, duration: 7 * 86400)
    let tenDegrees = Measurement(value: 10, unit: UnitAngle.degrees)

    func galacticCenterAltitude(at date: Date, coordinates: CLLocationCoordinate2D) -> Double {
        SolunarEvent(date: date, kind: .galacticCenterTransit, coordinates: coordinates).altitudeInDegrees
    }

    func expected(_ rising: SolunarEventKind, _ setting: SolunarEventKind, coordinates: CLLocationCoordinate2D) -> [Crossing] {
        var crossings: [Crossing] = []
        for event in Solunar.getEvents(interval: week, coordinates: coordinates, events: [rising, setting]) {
            crossings.append(Crossing(date: event.date, direction: event.kind == rising ? .rising : .setting))
        }
        return crossings
    }

    @Test
    func sunAtItsDefiningAltitudeMatchesSunriseAndSunset() throws {
        let altitude = Measurement(value: try #require(SolunarEventKind.sunrise.definingAltitude), unit: UnitAngle.degrees)

        let crossings = Solunar.crossings(of: .sun, altitude: altitude, in: week, coordinates: Constant.bend)

        #expect(crossings.count == 14)
        #expect(crossings == expected(.sunrise, .sunset, coordinates: Constant.bend))
    }

    @Test
    func moonAtItsDefiningAltitudeMatchesMoonriseAndMoonset() throws {
        let altitude = Measurement(value: LunarCalculator.moonDefiningAltitude, unit: UnitAngle.degrees)

        let crossings = Solunar.crossings(of: .moon, altitude: altitude, in: week, coordinates: Constant.bend)

        #expect(!crossings.isEmpty)
        #expect(crossings == expected(.moonrise, .moonset, coordinates: Constant.bend))
    }

    @Test
    func galacticCenterAtItsDefiningAltitudeMatchesRiseAndSet() {
        let altitude = Measurement(value: LunarCalculator.galacticCenterDefiningAltitude, unit: UnitAngle.degrees)

        let crossings = Solunar.crossings(of: .galacticCenter, altitude: altitude, in: week, coordinates: Constant.bend)

        #expect(!crossings.isEmpty)
        #expect(crossings == expected(.galacticCenterRise, .galacticCenterSet, coordinates: Constant.bend))
    }

    @Test
    func galacticCenterIsAtTheAltitudeWhenItCrosses() {
        let crossings = Solunar.crossings(of: .galacticCenter, altitude: tenDegrees, in: week, coordinates: Constant.bend)

        #expect(crossings.count == 14)
        for crossing in crossings {
            let altitude = galacticCenterAltitude(at: crossing.date, coordinates: Constant.bend)
            #expect(abs(altitude - 10) < 0.2, "\(altitude)° at \(crossing.date)")
        }
    }

    @Test
    func directionSaysWhichWayTheBodyIsMoving() {
        for crossing in Solunar.crossings(of: .galacticCenter, altitude: tenDegrees, in: week, coordinates: Constant.bend) {
            let before = galacticCenterAltitude(at: crossing.date.addingTimeInterval(-600), coordinates: Constant.bend)
            let after = galacticCenterAltitude(at: crossing.date.addingTimeInterval(600), coordinates: Constant.bend)
            #expect((after > before) == (crossing.direction == .rising))
        }
    }

    @Test
    func crossingsAlternateAndAreInOrder() throws {
        let crossings = Solunar.crossings(of: .galacticCenter, altitude: tenDegrees, in: week, coordinates: Constant.bend)

        for index in 1..<crossings.count {
            #expect(crossings[index - 1].date < crossings[index].date)
            #expect(crossings[index - 1].direction != crossings[index].direction)
        }
    }

    @Test
    func higherCrossingsFallBetweenRiseAndSet() throws {
        let day = DateInterval(start: "2026-07-10T00:00:00Z".toDate()!, duration: 86400)
        let events = Solunar.getEvents(interval: DateInterval(start: day.start, duration: 2 * 86400), coordinates: Constant.bend,
                                       events: [.galacticCenterRise, .galacticCenterSet])
        let rise = try #require(events.first(where: { $0.kind == .galacticCenterRise }))
        let set = try #require(events.first(where: { $0.kind == .galacticCenterSet && $0.date > rise.date }))

        let crossings = Solunar.crossings(of: .galacticCenter, altitude: tenDegrees,
                                          in: DateInterval(start: rise.date, end: set.date), coordinates: Constant.bend)

        #expect(crossings.count == 2)
        #expect(crossings.first?.direction == .rising)
        #expect(crossings.last?.direction == .setting)
    }

    @Test
    func altitudeTheBodyNeverReachesHasNoCrossings() {
        let high = Measurement(value: 80, unit: UnitAngle.degrees)

        #expect(Solunar.crossings(of: .sun, altitude: high, in: week, coordinates: Constant.bend).isEmpty)
        #expect(Solunar.crossings(of: .galacticCenter, altitude: tenDegrees, in: week, coordinates: Constant.longyearbyen).isEmpty)
    }

    @Test
    func altitudeUnitDoesNotMatter() {
        let radians = tenDegrees.converted(to: .radians)

        #expect(Solunar.crossings(of: .moon, altitude: radians, in: week, coordinates: Constant.bend)
                == Solunar.crossings(of: .moon, altitude: tenDegrees, in: week, coordinates: Constant.bend))
    }

    @Test
    func crossingsStayInsideTheInterval() {
        for body in [CelestialBody.sun, .moon, .galacticCenter] {
            for crossing in Solunar.crossings(of: body, altitude: tenDegrees, in: week, coordinates: Constant.bend) {
                #expect(crossing.date >= week.start && crossing.date < week.end)
                #expect(crossing.date == crossing.date.toNearestMinute())
            }
        }
    }
}
