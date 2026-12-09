import Foundation
import Testing
@testable import SunKit

struct LunarPhaseTests {
    let newMoon = "2026-04-17T11:53:00Z".toDate()!
    let firstQuarter = "2026-04-24T02:33:00Z".toDate()!
    let hour: TimeInterval = 3600
    let day: TimeInterval = 86400

    func pacificDay(_ start: String) -> DateInterval {
        DateInterval(start: start.toDate()!, duration: day)
    }

    @Test
    func aPrincipalPhaseLastsTheWholeDayThatContainsIt() {
        let april17 = pacificDay("2026-04-17T07:00:00Z")

        #expect(LunarPhase.current(at: april17.start, on: april17) == .new)
        #expect(LunarPhase.current(at: newMoon, on: april17) == .new)
        #expect(LunarPhase.current(at: april17.end.addingTimeInterval(-60), on: april17) == .new)
    }

    @Test
    func theDaysOnEitherSideAreNotThePrincipalPhase() {
        let april16 = pacificDay("2026-04-16T07:00:00Z")
        let april18 = pacificDay("2026-04-18T07:00:00Z")

        #expect(LunarPhase.current(at: april16.end.addingTimeInterval(-60), on: april16) == .waningCrescent)
        #expect(LunarPhase.current(at: april18.start, on: april18) == .waxingCrescent)
    }

    @Test
    func theDayDependsOnWhereItIs() {
        let utcApril24 = firstQuarter.utcDay
        let pacificApril23 = pacificDay("2026-04-23T07:00:00Z")
        let pacificApril24 = pacificDay("2026-04-24T07:00:00Z")

        #expect(LunarPhase.current(at: firstQuarter, on: utcApril24) == .firstQuarter)
        #expect(LunarPhase.current(at: firstQuarter, on: pacificApril23) == .firstQuarter)
        #expect(LunarPhase.current(at: pacificApril24.start, on: pacificApril24) == .waxingGibbous)
    }

    @Test
    func aPhaseAtTheEndOfTheDayBelongsToTheNextDay() {
        let endsAtNewMoon = DateInterval(start: newMoon.addingTimeInterval(-day), end: newMoon)
        let startsAtNewMoon = DateInterval(start: newMoon, duration: day)

        #expect(LunarPhase.current(at: endsAtNewMoon.start, on: endsAtNewMoon) == .waningCrescent)
        #expect(LunarPhase.current(at: newMoon, on: startsAtNewMoon) == .new)
    }

    @Test
    func phasesFollowTheCycleDayByDay() {
        let cycle: [LunarPhase] = [.new, .waxingCrescent, .firstQuarter, .waxingGibbous, .full, .waningGibbous, .lastQuarter, .waningCrescent]
        let start = "2026-01-01T00:00:00Z".toDate()!
        var seen: [LunarPhase] = []
        for index in 0..<365 {
            let interval = DateInterval(start: start.addingTimeInterval(Double(index) * day), duration: day)
            let phase = LunarPhase.current(at: interval.start.addingTimeInterval(12 * hour), on: interval)
            if seen.last != phase {
                seen.append(phase)
            }
        }

        #expect(seen.count > 90)
        for index in 1..<seen.count {
            let previous = cycle.firstIndex(of: seen[index - 1])!
            #expect(seen[index] == cycle[(previous + 1) % cycle.count], "\(seen[index - 1]) then \(seen[index])")
        }
    }

    @Test
    func aPrincipalPhaseIsOneDayLong() {
        let start = "2026-01-01T00:00:00Z".toDate()!
        var principalDays = 0
        for index in 0..<365 {
            let interval = DateInterval(start: start.addingTimeInterval(Double(index) * day), duration: day)
            let phase = LunarPhase.current(at: interval.start, on: interval)
            if [LunarPhase.new, .firstQuarter, .full, .lastQuarter].contains(phase) {
                principalDays += 1
            }
        }
        let events = Solunar.events(of: SolunarEventKind.moonPhaseEvents,
                                    in: DateInterval(start: start, duration: 365 * day),
                                    coordinates: Constant.bend)

        #expect(principalDays == events.count)
    }

    @Test
    func aPhaseEventKindMapsToItsPhase() {
        #expect(LunarPhase(kind: .newMoon) == .new)
        #expect(LunarPhase(kind: .firstQuarter) == .firstQuarter)
        #expect(LunarPhase(kind: .fullMoon) == .full)
        #expect(LunarPhase(kind: .lastQuarter) == .lastQuarter)
        #expect(LunarPhase(kind: .moonrise) == nil)
        #expect(LunarPhase(kind: .sunrise) == nil)
    }

    @Test
    func rawValuesAreNotDisplayText() throws {
        #expect(LunarPhase.new.rawValue == "new")
        #expect(LunarPhase.waxingGibbous.rawValue == "waxingGibbous")
        #expect(LunarPhase.new.name == "New Moon")
        #expect(LunarPhase.waxingGibbous.name == "Waxing Gibbous")

        let encoded = try JSONEncoder().encode([LunarPhase.full])
        #expect(String(decoding: encoded, as: UTF8.self) == "[\"full\"]")
        #expect(try JSONDecoder().decode([LunarPhase].self, from: encoded) == [.full])
    }
}
