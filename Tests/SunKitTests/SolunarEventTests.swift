import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct SolunarEventTests {
    let date = "2026-03-11T14:29:00Z".toDate()!

    @Test
    func labeledInitializerSetsDateAndKind() {
        let event = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)

        #expect(event.date == date)
        #expect(event.kind == .sunrise)
    }

    @Test
    func measurementsAgreeWithDegrees() {
        let event = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)

        #expect(event.azimuth == Measurement(value: event.azimuthAngleInDegrees, unit: UnitAngle.degrees))
        #expect(event.altitude == Measurement(value: event.altitudeInDegrees, unit: UnitAngle.degrees))
    }

    @Test
    func sameDateAndKindAreEqual() {
        let first = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)
        let second = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)

        #expect(first == second)
        #expect(first.hashValue == second.hashValue)
    }

    @Test
    func equalityIgnoresTheLocation() {
        let bend = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)
        let cupertino = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.cupertino)

        #expect(bend.azimuthAngleInDegrees != cupertino.azimuthAngleInDegrees)
        #expect(bend == cupertino)
    }

    @Test
    func differentKindsAreNotEqual() {
        let sunrise = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)
        let civilDawnEnd = SolunarEvent(date: date, kind: .civilDawnEnd, coordinates: Constant.bend)

        #expect(sunrise != civilDawnEnd)
    }

    @Test
    func differentDatesAreNotEqual() {
        let first = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)
        let second = SolunarEvent(date: date.addingTimeInterval(60), kind: .sunrise, coordinates: Constant.bend)

        #expect(first != second)
    }

    @Test
    func eventsCollapseInASet() {
        let first = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)
        let second = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)
        let third = SolunarEvent(date: date, kind: .sunset, coordinates: Constant.bend)

        #expect(Set([first, second, third]).count == 2)
    }

    @Test
    func identifierIsTheEvent() {
        let event = SolunarEvent(date: date, kind: .sunrise, coordinates: Constant.bend)

        #expect(event.id == event)
    }

    @Test
    func codingRoundTripKeepsTheEvent() throws {
        let event = SolunarEvent(date: date, kind: .moonrise, coordinates: Constant.bend)

        let decoded = try JSONDecoder().decode(SolunarEvent.self, from: JSONEncoder().encode(event))

        #expect(decoded == event)
        #expect(decoded.azimuthAngleInDegrees == event.azimuthAngleInDegrees)
        #expect(decoded.altitudeInDegrees == event.altitudeInDegrees)
    }
}
