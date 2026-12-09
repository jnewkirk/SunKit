import Foundation
import SwiftAA

public enum CelestialBody: Sendable {
    case sun
    case moon
    case galacticCenter
}

extension CelestialBody {
    func equatorialCoordinates(at julianDay: JulianDay) -> EquatorialCoordinates {
        switch self {
        case .sun:
            return Sun(julianDay: julianDay).equatorialCoordinates
        case .moon:
            return Moon(julianDay: julianDay).equatorialCoordinates
        case .galacticCenter:
            return Constant.precessedGalacticCenter(on: julianDay)
        }
    }

    func parallax(at julianDay: JulianDay) -> Double {
        switch self {
        case .moon:
            return Moon(julianDay: julianDay).horizontalParallax.value
        case .sun, .galacticCenter:
            return 0
        }
    }

    static func observedAltitude(_ altitude: Double, parallax: Double) -> Double {
        altitude - parallax * cos(altitude * .pi / 180)
    }

    func position(at date: Date, for location: GeographicCoordinates) -> CelestialPosition {
        let julianDay = JulianDay(date)
        let horizontal = equatorialCoordinates(at: julianDay).makeHorizontalCoordinates(for: location, at: julianDay)
        return CelestialPosition(azimuthAngleInDegrees: horizontal.northBasedAzimuth.value,
                                 altitudeInDegrees: Self.observedAltitude(horizontal.altitude.value, parallax: parallax(at: julianDay)))
    }

    var horizonAltitude: Double {
        switch self {
        case .sun:
            return SolarCalculator.official.value
        case .moon:
            return LunarCalculator.moonDefiningAltitude
        case .galacticCenter:
            return LunarCalculator.galacticCenterDefiningAltitude
        }
    }

    func horizonState(at altitude: Double) -> HorizonState {
        altitude > horizonAltitude ? .risen : .set
    }

    var hourAngleRate: Double {
        switch self {
        case .sun:
            return 360 / 86_400
        case .moon:
            return 360 / (24.84 * 3600)
        case .galacticCenter:
            return 360 / 86_164.1
        }
    }
}

public enum CrossingDirection: Sendable {
    case rising
    case setting
}

public struct Crossing: Hashable, Sendable {
    public let date: Date
    public let direction: CrossingDirection
}

final class Ephemeris {
    private let body: CelestialBody
    private var nodes: [Int: (rightAscension: Double, declination: Double, parallax: Double)] = [:]
    private var precessedByDay: [Int: EquatorialCoordinates] = [:]

    init(body: CelestialBody) {
        self.body = body
    }

    func equatorialCoordinates(at date: Date) -> EquatorialCoordinates {
        if body == .galacticCenter {
            return precessedGalacticCenter(at: date)
        }

        let hours = date.timeIntervalSinceReferenceDate / 3600
        let index = Int(hours.rounded(.down))
        let fraction = hours - Double(index)
        let before = node(index)
        let after = node(index + 1)

        var change = after.rightAscension - before.rightAscension
        if change > 180 {
            change -= 360
        } else if change < -180 {
            change += 360
        }
        var rightAscension = (before.rightAscension + change * fraction).truncatingRemainder(dividingBy: 360)
        if rightAscension < 0 {
            rightAscension += 360
        }
        let declination = before.declination + (after.declination - before.declination) * fraction

        return EquatorialCoordinates(alpha: Hour(rightAscension / 15), delta: Degree(declination))
    }

    func parallax(at date: Date) -> Double {
        guard body == .moon else { return 0 }

        let hours = date.timeIntervalSinceReferenceDate / 3600
        let index = Int(hours.rounded(.down))
        let fraction = hours - Double(index)
        let before = node(index)
        let after = node(index + 1)
        return before.parallax + (after.parallax - before.parallax) * fraction
    }

    private func precessedGalacticCenter(at date: Date) -> EquatorialCoordinates {
        let day = Int((date.timeIntervalSinceReferenceDate / 86_400).rounded(.down))
        if let cached = precessedByDay[day] {
            return cached
        }
        let noon = Date(timeIntervalSinceReferenceDate: (Double(day) + 0.5) * 86_400)
        let coordinates = Constant.precessedGalacticCenter(on: JulianDay(noon))
        precessedByDay[day] = coordinates
        return coordinates
    }

    private func node(_ index: Int) -> (rightAscension: Double, declination: Double, parallax: Double) {
        if let cached = nodes[index] {
            return cached
        }
        let date = Date(timeIntervalSinceReferenceDate: Double(index) * 3600)
        let julianDay = JulianDay(date)
        let coordinates = body.equatorialCoordinates(at: julianDay)
        let node = (rightAscension: coordinates.alpha.value * 15, declination: coordinates.delta.value, parallax: body.parallax(at: julianDay))
        nodes[index] = node
        return node
    }
}

enum CrossingFinder {
    static let minimumStep: TimeInterval = 60
    static let maximumStep: TimeInterval = 6 * 3600

    static let tolerance: TimeInterval = 1

    static func crossingDates(of body: CelestialBody,
                              direction: CrossingDirection,
                              altitude: Double,
                              in interval: DateInterval,
                              for location: GeographicCoordinates) -> [Date] {
        var dates: [Date] = []
        for crossing in crossings(of: body, altitude: altitude, in: interval, for: location)
        where crossing.direction == direction {
            dates.append(crossing.date)
        }
        return dates
    }

    static func crossings(of body: CelestialBody,
                          altitude: Double,
                          in interval: DateInterval,
                          for location: GeographicCoordinates) -> [Crossing] {
        let ephemeris = Ephemeris(body: body)
        func value(_ date: Date) -> Double {
            height(ephemeris, at: date, for: location, above: altitude)
        }

        var found: [Crossing] = []
        for crossing in crossings(ephemeris, altitude: altitude, in: widened(interval), for: location) {
            let minute = roundedMinute(crossing.date, value)
            if interval.start <= minute && minute < interval.end {
                found.append(Crossing(date: minute, direction: crossing.direction))
            }
        }
        return found
    }

    static func transitDates(of body: CelestialBody,
                             minimumAltitude: Double? = nil,
                             in interval: DateInterval,
                             for location: GeographicCoordinates) -> [Date] {
        let ephemeris = Ephemeris(body: body)
        func value(_ date: Date) -> Double {
            hourAngle(ephemeris, at: date, for: location)
        }

        var dates: [Date] = []
        for date in transits(ephemeris, body: body, in: widened(interval), for: location) {
            if let minimumAltitude,
               body.position(at: date, for: location).altitudeInDegrees < minimumAltitude {
                continue
            }
            let minute = roundedMinute(date, value)
            if interval.start <= minute && minute < interval.end {
                dates.append(minute)
            }
        }
        return dates
    }

    private static func widened(_ interval: DateInterval) -> DateInterval {
        DateInterval(start: interval.start.addingTimeInterval(-31), end: interval.end.addingTimeInterval(31))
    }

    private static func roundedMinute(_ estimate: Date, _ value: (Date) -> Double) -> Date {
        let minute = estimate.toNearestMinute()
        let negativeBefore = value(minute.addingTimeInterval(-30)) < 0
        let negativeAfter = value(minute.addingTimeInterval(30)) < 0
        if negativeBefore != negativeAfter {
            return minute
        }
        return minute.addingTimeInterval(estimate < minute ? -60 : 60)
    }

    private static func maximumRate(latitude: Double) -> Double {
        1.02 * (15.05 * abs(cos(latitude * .pi / 180)) + 0.6) / 3600
    }

    private static func height(_ ephemeris: Ephemeris,
                               at date: Date,
                               for location: GeographicCoordinates,
                               above altitude: Double) -> Double {
        let horizontal = ephemeris.equatorialCoordinates(at: date)
            .makeHorizontalCoordinates(for: location, at: JulianDay(date))
        return CelestialBody.observedAltitude(horizontal.altitude.value, parallax: ephemeris.parallax(at: date)) - altitude
    }

    private static func hourAngle(_ ephemeris: Ephemeris,
                                  at date: Date,
                                  for location: GeographicCoordinates) -> Double {
        let julianDay = JulianDay(date)
        let siderealTime = julianDay.meanLocalSiderealTime(longitude: location.longitude).value * 15
        let rightAscension = ephemeris.equatorialCoordinates(at: date).alpha.value * 15
        var angle = (siderealTime - rightAscension).truncatingRemainder(dividingBy: 360)
        if angle > 180 {
            angle -= 360
        } else if angle <= -180 {
            angle += 360
        }
        return angle
    }

    private static func crossings(_ ephemeris: Ephemeris,
                                  altitude: Double,
                                  in interval: DateInterval,
                                  for location: GeographicCoordinates) -> [Crossing] {
        func value(_ date: Date) -> Double {
            height(ephemeris, at: date, for: location, above: altitude)
        }

        let rate = maximumRate(latitude: location.latitude.value)
        var found: [Crossing] = []
        var previousDate = interval.start
        var previousHeight = value(previousDate)

        while previousDate < interval.end {
            let reachable = abs(previousHeight) / rate
            let stride = min(max(reachable, minimumStep), maximumStep)
            let nextDate = min(previousDate.addingTimeInterval(stride), interval.end)
            let nextHeight = value(nextDate)

            if previousHeight < 0 && nextHeight >= 0 {
                found.append(Crossing(date: bisect(value, from: previousDate, to: nextDate), direction: .rising))
            } else if previousHeight >= 0 && nextHeight < 0 {
                found.append(Crossing(date: bisect(value, from: previousDate, to: nextDate), direction: .setting))
            }

            previousDate = nextDate
            previousHeight = nextHeight
        }
        return found
    }

    private static func transits(_ ephemeris: Ephemeris,
                                 body: CelestialBody,
                                 in interval: DateInterval,
                                 for location: GeographicCoordinates) -> [Date] {
        func refine(_ start: Date) -> Date {
            var date = start
            for _ in 0..<6 {
                let correction = -hourAngle(ephemeris, at: date, for: location) / body.hourAngleRate
                date = date.addingTimeInterval(correction)
                if abs(correction) < 0.5 {
                    break
                }
            }
            return date
        }

        let period = 360 / body.hourAngleRate
        var found: [Date] = []
        var date = refine(interval.start)
        if date < interval.start {
            date = refine(date.addingTimeInterval(period))
        }
        while date < interval.end {
            found.append(date)
            date = refine(date.addingTimeInterval(period))
        }
        return found
    }

    private static func bisect(_ value: (Date) -> Double, from start: Date, to end: Date) -> Date {
        var low = start
        var high = end
        let lowIsNegative = value(low) < 0
        while high.timeIntervalSince(low) > tolerance {
            let middle = low.addingTimeInterval(high.timeIntervalSince(low) / 2)
            if (value(middle) < 0) == lowIsNegative {
                low = middle
            } else {
                high = middle
            }
        }
        return low.addingTimeInterval(high.timeIntervalSince(low) / 2)
    }
}
