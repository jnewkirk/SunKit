import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct NextEventTests {
    let spring = "2026-04-01T00:00:00Z".toDate()!
    let polarNight = "2026-11-15T00:00:00Z".toDate()!

    @Test
    func returnsTheFirstOfSeveralKinds() throws {
        let kinds: [SolunarEventKind] = [.sunrise, .sunset]
        let expected = try #require(Solunar.events(of: kinds,
                                                   in: DateInterval(start: spring, duration: 2 * 86400),
                                                   coordinates: Constant.bend).first)

        let event = Solunar.nextEvent(of: kinds, from: spring, coordinates: Constant.bend)

        #expect(event == expected)
    }

    @Test
    func findsTheNextNewMoon() throws {
        let event = try #require(Solunar.nextEvent(of: [.newMoon], from: spring, coordinates: Constant.bend))

        event.verifySolunarEvent("2026-04-17T11:53:00Z", SolunarEventKind.newMoon)
    }

    @Test
    func findsTheNextPhaseOfAnyKind() throws {
        let afterNewMoon = "2026-04-18T00:00:00Z".toDate()!

        let event = try #require(Solunar.nextEvent(of: SolunarEventKind.moonPhaseEvents, from: afterNewMoon, coordinates: Constant.bend))

        event.verifySolunarEvent("2026-04-24T02:33:00Z", SolunarEventKind.firstQuarter)
    }

    @Test
    func findsAMoonriseAcrossADayWithoutOne() throws {
        for day in 0..<30 {
            let start = spring.addingTimeInterval(Double(day) * 86400)
            let expected = try #require(Solunar.events(of: [.moonrise],
                                                       in: DateInterval(start: start, duration: 3 * 86400),
                                                       coordinates: Constant.bend).first)

            #expect(Solunar.nextEvent(of: [.moonrise], from: start, coordinates: Constant.bend) == expected)
        }
    }

    @Test
    func findsTheSunriseThatEndsPolarNight() throws {
        let event = try #require(Solunar.nextEvent(of: [.sunrise], from: polarNight, coordinates: Constant.longyearbyen))

        #expect(event.kind == .sunrise)
        #expect(event.date > "2027-02-01T00:00:00Z".toDate()!)
        #expect(event.date < "2027-03-01T00:00:00Z".toDate()!)
    }

    @Test
    func returnsNilWhenNothingFallsWithinTheBound() {
        #expect(Solunar.nextEvent(of: [.sunrise], from: polarNight, coordinates: Constant.longyearbyen, within: 30) == nil)
    }

    @Test
    func boundIsExclusiveAtItsEnd() throws {
        let newMoon = "2026-04-17T11:53:00Z".toDate()!
        let tenDaysBefore = newMoon.addingTimeInterval(-10 * 86400)

        #expect(Solunar.nextEvent(of: [.newMoon], from: tenDaysBefore, coordinates: Constant.bend, within: 10) == nil)
        #expect(Solunar.nextEvent(of: [.newMoon], from: tenDaysBefore, coordinates: Constant.bend, within: 11)?.date == newMoon)
    }

    @Test
    func includesAnEventAtTheStartDate() throws {
        let first = try #require(Solunar.nextEvent(of: [.sunrise], from: spring, coordinates: Constant.bend))

        #expect(Solunar.nextEvent(of: [.sunrise], from: first.date, coordinates: Constant.bend) == first)
        #expect(Solunar.nextEvent(of: [.sunrise], from: first.date.addingTimeInterval(60), coordinates: Constant.bend) != first)
    }

    @Test
    func returnsNilForNoKindsOrNoDays() {
        #expect(Solunar.nextEvent(of: [], from: spring, coordinates: Constant.bend, within: 3) == nil)
        #expect(Solunar.nextEvent(of: [.sunrise], from: spring, coordinates: Constant.bend, within: 0) == nil)
        #expect(Solunar.nextEvent(of: [.sunrise], from: spring, coordinates: Constant.bend, within: -5) == nil)
    }
}
