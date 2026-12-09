import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct VisibilityTests {
    let spring = DateInterval(start: "2026-04-01T07:00:00Z".toDate()!, duration: 86400)
    let midsummer = DateInterval(start: "2026-06-21T00:00:00Z".toDate()!, duration: 86400)
    let midwinter = DateInterval(start: "2026-12-21T00:00:00Z".toDate()!, duration: 86400)
    let bodies = [CelestialBody.sun, .moon, .galacticCenter]

    @Test
    func anOrdinaryDayCrossesTheHorizon() {
        for body in bodies {
            #expect(Solunar.visibility(of: body, on: spring, coordinates: Constant.bend) == .crossesHorizon)
        }
    }

    @Test
    func midnightSunIsAlwaysUp() {
        #expect(Solunar.visibility(of: .sun, on: midsummer, coordinates: Constant.longyearbyen) == .alwaysUp)
        #expect(Solunar.visibility(of: .sun, on: midwinter, coordinates: Constant.mcMurdo) == .alwaysUp)
    }

    @Test
    func polarNightIsAlwaysDown() {
        #expect(Solunar.visibility(of: .sun, on: midwinter, coordinates: Constant.longyearbyen) == .alwaysDown)
        #expect(Solunar.visibility(of: .sun, on: midsummer, coordinates: Constant.mcMurdo) == .alwaysDown)
    }

    @Test
    func galacticCenterNeverRisesInTheHighArcticAndNeverSetsInAntarctica() {
        #expect(Solunar.visibility(of: .galacticCenter, on: spring, coordinates: Constant.longyearbyen) == .alwaysDown)
        #expect(Solunar.visibility(of: .galacticCenter, on: spring, coordinates: Constant.mcMurdo) == .alwaysUp)
    }

    @Test
    func aDayWithOnlyAMoonriseStillCrossesTheHorizon() throws {
        var found = 0
        for day in 0..<30 {
            let interval = DateInterval(start: spring.start.addingTimeInterval(Double(day) * 86400), duration: 86400)
            let events = Solunar.getEvents(interval: interval, coordinates: Constant.bend, events: [.moonrise, .moonset])
            guard events.count == 1 else { continue }
            found += 1

            #expect(Solunar.visibility(of: .moon, on: interval, coordinates: Constant.bend) == .crossesHorizon)
        }
        #expect(found > 0)
    }

    @Test
    func agreesWithRiseAndSetEventsThroughAPolarYear() {
        let kinds: [(CelestialBody, [SolunarEventKind])] = [(.sun, [.sunrise, .sunset]),
                                                            (.moon, [.moonrise, .moonset]),
                                                            (.galacticCenter, [.galacticCenterRise, .galacticCenterSet])]
        var seen: Set<Visibility> = []
        for (body, events) in kinds {
            for day in 0..<365 {
                let interval = DateInterval(start: midwinter.start.addingTimeInterval(Double(day) * 86400), duration: 86400)
                let visibility = Solunar.visibility(of: body, on: interval, coordinates: Constant.longyearbyen)
                let hasEvents = !Solunar.getEvents(interval: interval, coordinates: Constant.longyearbyen, events: events).isEmpty
                seen.insert(visibility)

                #expect((visibility == .crossesHorizon) == hasEvents, "\(body) on \(interval.start)")
                if !hasEvents {
                    let middle = Solunar.position(of: body, at: interval.start.addingTimeInterval(43200), coordinates: Constant.longyearbyen)
                    #expect((visibility == .alwaysUp) == (middle.altitudeInDegrees > body.horizonAltitude), "\(body) on \(interval.start)")
                }
            }
        }
        #expect(seen == Set(Visibility.allCases))
    }
}
