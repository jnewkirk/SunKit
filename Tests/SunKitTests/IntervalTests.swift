import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct IntervalTests {
    let spring = "2026-04-01T00:00:00Z".toDate()!
    let midsummer = "2026-06-21T12:00:00Z".toDate()!
    let midwinter = "2026-12-21T12:00:00Z".toDate()!
    let hour: TimeInterval = 3600
    let day: TimeInterval = 86400

    func dates(_ kind: SolunarEventKind, in interval: DateInterval, coordinates: CLLocationCoordinate2D) -> [Date] {
        var dates: [Date] = []
        for event in Solunar.getEvents(interval: interval, coordinates: coordinates, events: [kind]) {
            dates.append(event.date)
        }
        return dates
    }

    @Test
    func nightsRunFromSunsetToTheNextSunrise() {
        let nights = Solunar.nights(from: spring, coordinates: Constant.bend, count: 3)
        let window = DateInterval(start: spring, duration: 5 * day)
        let sunsets = dates(.sunset, in: window, coordinates: Constant.bend)
        let sunrises = dates(.sunrise, in: window, coordinates: Constant.bend)

        #expect(nights.count == 3)
        for index in nights.indices {
            #expect(nights[index].start == sunsets[index])
            #expect(nights[index].end == sunrises[index])
            #expect(nights[index].duration > 6 * hour && nights[index].duration < 18 * hour)
        }
    }

    @Test
    func nightsAreInOrderAndDoNotOverlap() {
        let nights = Solunar.nights(from: spring, coordinates: Constant.bend, count: 10)

        #expect(nights.count == 10)
        for index in 1..<nights.count {
            #expect(nights[index - 1].end < nights[index].start)
        }
    }

    @Test
    func aNightInProgressIsReturnedWhole() throws {
        let first = try #require(Solunar.nights(from: spring, coordinates: Constant.bend, count: 1).first)
        let duringTheNight = first.start.addingTimeInterval(2 * hour)

        let nights = Solunar.nights(from: duringTheNight, coordinates: Constant.bend, count: 2)

        #expect(nights.count == 2)
        #expect(nights.first == first)
    }

    @Test
    func aNightThatEndsAtTheDateIsLeftOut() throws {
        let nights = Solunar.nights(from: spring, coordinates: Constant.bend, count: 2)
        let first = try #require(nights.first)

        #expect(Solunar.nights(from: first.end, coordinates: Constant.bend, count: 1) == [nights[1]])
        #expect(Solunar.nights(from: first.end.addingTimeInterval(-60), coordinates: Constant.bend, count: 1) == [first])
    }

    @Test
    func darknessFallsInsideItsNight() {
        let nights = Solunar.nights(from: spring, coordinates: Constant.bend, count: 5)
        let darkness = Solunar.darkness(from: spring, coordinates: Constant.bend, count: 5)

        #expect(darkness.count == 5)
        for index in darkness.indices {
            #expect(nights[index].start < darkness[index].start)
            #expect(darkness[index].end < nights[index].end)
        }
    }

    @Test
    func darknessRunsFromAstronomicalDuskToDawn() {
        let darkness = Solunar.darkness(from: spring, coordinates: Constant.bend, count: 3)
        let window = DateInterval(start: spring, duration: 5 * day)

        #expect(darkness.count == 3)
        for index in darkness.indices {
            #expect(darkness[index].start == dates(.astronomicalDuskEnd, in: window, coordinates: Constant.bend)[index])
            #expect(darkness[index].end == dates(.astronomicalDawnStart, in: window, coordinates: Constant.bend)[index])
        }
    }

    @Test
    func nightsAndDarknessAreNamedPairs() {
        #expect(Solunar.nights(from: spring, coordinates: Constant.bend, count: 4)
                == Solunar.intervals(opening: .sunset, closing: .sunrise, from: spring, coordinates: Constant.bend, count: 4))
        #expect(Solunar.darkness(from: spring, coordinates: Constant.bend, count: 4)
                == Solunar.intervals(opening: .astronomicalDuskEnd, closing: .astronomicalDawnStart, from: spring, coordinates: Constant.bend, count: 4))
    }

    @Test
    func pairsGiveBlueHourAndGoldenHour() {
        let window = DateInterval(start: spring, duration: 3 * day)
        let pairs: [(SolunarEventKind, SolunarEventKind)] = [(.blueHourDawnStart, .blueHourDawnEnd), (.blueHourDuskStart, .blueHourDuskEnd),
                                                             (.goldenHourDawnStart, .goldenHourDawnEnd), (.goldenHourDuskStart, .goldenHourDuskEnd)]
        for (opening, closing) in pairs {
            let intervals = Solunar.intervals(opening: opening, closing: closing, in: window, coordinates: Constant.bend)

            #expect(intervals.count == 3, "\(opening)")
            for interval in intervals {
                #expect(interval.duration >= 5 * 60 && interval.duration <= 90 * 60, "\(opening): \(interval.duration / 60) minutes")
            }
        }
    }

    @Test
    func anIntervalThatOverlapsTheWindowIsReturnedWhole() throws {
        let night = try #require(Solunar.nights(from: spring, coordinates: Constant.bend, count: 1).first)
        let insideTheNight = DateInterval(start: night.start.addingTimeInterval(2 * hour), duration: hour)

        #expect(Solunar.intervals(opening: .sunset, closing: .sunrise, in: insideTheNight, coordinates: Constant.bend) == [night])
    }

    @Test
    func aWindowBetweenIntervalsIsEmpty() throws {
        let night = try #require(Solunar.nights(from: spring, coordinates: Constant.bend, count: 1).first)
        let daytime = DateInterval(start: night.end.addingTimeInterval(2 * hour), duration: hour)

        #expect(Solunar.intervals(opening: .sunset, closing: .sunrise, in: daytime, coordinates: Constant.bend).isEmpty)
    }

    @Test
    func polarNightIsOneLongNight() throws {
        let night = try #require(Solunar.nights(from: midwinter, coordinates: Constant.longyearbyen, count: 1).first)

        #expect(night.start < midwinter)
        #expect(night.end > midwinter)
        #expect(night.duration > 100 * day)
        #expect(night.end == Solunar.nextEvent(of: [.sunrise], from: midwinter, coordinates: Constant.longyearbyen)?.date)
    }

    @Test
    func midnightSunHasNoNightUntilTheSunSets() throws {
        #expect(Solunar.nights(from: midsummer, coordinates: Constant.longyearbyen, count: 1, within: 30).isEmpty)

        let night = try #require(Solunar.nights(from: midsummer, coordinates: Constant.longyearbyen, count: 1).first)
        #expect(night.start == Solunar.nextEvent(of: [.sunset], from: midsummer, coordinates: Constant.longyearbyen)?.date)
        #expect(night.duration < 2 * hour)
    }

    @Test
    func summerWithoutAstronomicalDarknessHasNoDarkness() {
        #expect(Solunar.darkness(from: midsummer, coordinates: Constant.anchorage, count: 1, within: 30).isEmpty)
    }

    @Test
    func aDuskThatNeverEndsIsNotPairedWithALaterOne() {
        let week = DateInterval(start: midsummer, duration: 7 * day)

        let intervals = Solunar.intervals(opening: .blueHourDuskStart, closing: .blueHourDuskEnd, in: week, coordinates: Constant.anchorage)

        #expect(!dates(.blueHourDuskStart, in: week, coordinates: Constant.anchorage).isEmpty)
        #expect(intervals.isEmpty)
    }

    @Test
    func noCountNoDaysOrOneKindGivesNothing() {
        #expect(Solunar.nights(from: spring, coordinates: Constant.bend, count: 0).isEmpty)
        #expect(Solunar.nights(from: spring, coordinates: Constant.bend, count: -1).isEmpty)
        #expect(Solunar.nights(from: spring, coordinates: Constant.bend, count: 1, within: 0).isEmpty)
        #expect(Solunar.intervals(opening: .sunset, closing: .sunset, in: DateInterval(start: spring, duration: 3 * day), coordinates: Constant.bend).isEmpty)
    }
}
