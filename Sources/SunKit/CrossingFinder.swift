import Foundation
import SwiftAA

enum Body: Sendable {
    case sun
    case moon
    case galacticCenter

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

    func horizontalCoordinates(at date: Date, for location: GeographicCoordinates) -> HorizontalCoordinates {
        let julianDay = JulianDay(date)
        return equatorialCoordinates(at: julianDay).makeHorizontalCoordinates(for: location, at: julianDay)
    }

    /// How fast the hour angle grows, in degrees per second.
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

enum CrossingDirection: Sendable {
    case rising
    case setting
}

struct Crossing: Sendable {
    let date: Date
    let direction: CrossingDirection
}

/// Equatorial coordinates of one body over one scan.
///
/// The Sun and Moon are computed on the hour, only for hours a scan touches, and
/// interpolated linearly between. Over an hour that is within about 0.001° for the
/// Moon, under 0.3 s of timing. The galactic center is precessed once per UT day, at
/// noon; precession over half a day is about 0.07", far below the bisection tolerance.
final class Ephemeris {
    private let body: Body
    private var nodes: [Int: (rightAscension: Double, declination: Double)] = [:]
    private var precessedByDay: [Int: EquatorialCoordinates] = [:]

    init(body: Body) {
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

        // Right ascension in degrees, interpolated the short way across 0°/360°.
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

    private func node(_ index: Int) -> (rightAscension: Double, declination: Double) {
        if let cached = nodes[index] {
            return cached
        }
        let date = Date(timeIntervalSinceReferenceDate: Double(index) * 3600)
        let coordinates = body.equatorialCoordinates(at: JulianDay(date))
        let node = (rightAscension: coordinates.alpha.value * 15, declination: coordinates.delta.value)
        nodes[index] = node
        return node
    }
}

enum CrossingFinder {
    /// Smallest and largest jump between samples.
    static let minimumStep: TimeInterval = 60
    static let maximumStep: TimeInterval = 6 * 3600

    /// Bisection stops when the bracket is narrower than this. Results are rounded to the minute.
    static let tolerance: TimeInterval = 1

    // MARK: Calculator entry points
    //
    // Both entry points round first and then test, half-open: an event belongs to `interval`
    // when start <= minute < end, using the minute that is returned. The scan runs a little past
    // each end so a crossing just outside the interval that rounds into it is still found.

    static func crossingDates(of body: Body,
                              direction: CrossingDirection,
                              altitude: Double,
                              in interval: DateInterval,
                              for location: GeographicCoordinates) -> [Date] {
        let ephemeris = Ephemeris(body: body)
        func value(_ date: Date) -> Double {
            height(ephemeris, at: date, for: location, above: altitude)
        }

        var dates: [Date] = []
        for crossing in crossings(ephemeris, altitude: altitude, in: widened(interval), for: location)
        where crossing.direction == direction {
            let minute = roundedMinute(crossing.date, value)
            if interval.start <= minute && minute < interval.end {
                dates.append(minute)
            }
        }
        return dates
    }

    static func transitDates(of body: Body,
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
               body.horizontalCoordinates(at: date, for: location).altitude.value < minimumAltitude {
                continue
            }
            let minute = roundedMinute(date, value)
            if interval.start <= minute && minute < interval.end {
                dates.append(minute)
            }
        }
        return dates
    }

    /// The interval plus the half minute on each side whose crossings can round into it, and a
    /// second for bisection.
    private static func widened(_ interval: DateInterval) -> DateInterval {
        DateInterval(start: interval.start.addingTimeInterval(-31), end: interval.end.addingTimeInterval(31))
    }

    /// The minute a crossing rounds to, decided by the sign of `value` at the half minutes on
    /// either side.
    ///
    /// `estimate` is within a second of the crossing, but where exactly depends on how the scan
    /// bracketed it, so two windows that share an event could round it to neighboring minutes.
    /// The signs at fixed half minutes do not depend on the scan, so every window rounds the same
    /// crossing to the same minute.
    private static func roundedMinute(_ estimate: Date, _ value: (Date) -> Double) -> Date {
        let minute = estimate.toNearestMinute()
        let negativeBefore = value(minute.addingTimeInterval(-30)) < 0
        let negativeAfter = value(minute.addingTimeInterval(30)) < 0
        if negativeBefore != negativeAfter {
            return minute
        }
        // The crossing is just past the half minute on the estimate's side.
        return minute.addingTimeInterval(estimate < minute ? -60 : 60)
    }

    // MARK: Primitive

    /// The fastest any SunKit body's altitude can change at this latitude, in degrees per second.
    /// |dh/dt| = ω·cos φ·|sin A| ≤ ω·cos φ, plus 0.6°/h for the Moon's own motion.
    private static func maximumRate(latitude: Double) -> Double {
        (15.05 * abs(cos(latitude * .pi / 180)) + 0.6) / 3600
    }

    /// Degrees the body is above `altitude`; negative below it.
    private static func height(_ ephemeris: Ephemeris,
                               at date: Date,
                               for location: GeographicCoordinates,
                               above altitude: Double) -> Double {
        let horizontal = ephemeris.equatorialCoordinates(at: date)
            .makeHorizontalCoordinates(for: location, at: JulianDay(date))
        return horizontal.altitude.value - altitude
    }

    /// Hour angle in degrees, in (-180, 180]. Negative east of the meridian, zero at the upper
    /// transit, positive west.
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

    /// Every time in `interval` at which `body` crosses `altitude` degrees.
    ///
    /// Each jump is as long as the body needs, at its fastest possible rate, to reach the
    /// threshold, so no crossing can fall between two samples. The only events this can
    /// miss are grazes shorter than `minimumStep`.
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
            // The body cannot reach the threshold sooner than this.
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

    /// Every upper transit of `body` in `interval`: the moment its hour angle passes zero.
    private static func transits(_ ephemeris: Ephemeris,
                                 body: Body,
                                 in interval: DateInterval,
                                 for location: GeographicCoordinates) -> [Date] {
        // Newton's method on the hour angle, using its nominal rate as the derivative.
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

    // MARK: Root finding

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
