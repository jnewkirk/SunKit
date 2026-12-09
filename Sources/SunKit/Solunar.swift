import Foundation
import CoreLocation
import SwiftAA

public struct Solunar {
    public static func current(date: Date, coordinates: CLLocationCoordinate2D) -> SolunarStatus {
        let geoCoordinates = GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude))
        let julianDay = JulianDay(date)

        let sun = CelestialBody.sun.position(at: date, for: geoCoordinates)
        let moon = CelestialBody.moon.position(at: date, for: geoCoordinates)
        let galacticCenter = CelestialBody.galacticCenter.position(at: date, for: geoCoordinates)

        return SolunarStatus(
            magicHour: MagicHour.from(altitude: sun.altitudeInDegrees),
            moonIllumination: Moon(julianDay: julianDay).illuminatedFraction(),
            moonState: CelestialBody.moon.horizonState(at: moon.altitudeInDegrees),
            moonAzimuthAngleInDegrees: moon.azimuthAngleInDegrees,
            moonAltitudeInDegrees: moon.altitudeInDegrees,
            solarState: SolarState.from(altitude: sun.altitudeInDegrees),
            galacticCenterState: CelestialBody.galacticCenter.horizonState(at: galacticCenter.altitudeInDegrees),
            sunAzimuthAngleInDegrees: sun.azimuthAngleInDegrees,
            sunAltitudeInDegrees: sun.altitudeInDegrees
        )
    }

    public static func getEvents(interval: DateInterval,
                                 coordinates: CLLocationCoordinate2D,
                                 events: [SolunarEventKind]) -> [SolunarEvent] {
        let geoCoordinates = GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude))

        var results: [SolunarEvent] = []
        for event in events {
            getEvents(interval: interval, coordinates: geoCoordinates, event: event, results: &results)
        }
        return results.sorted(by: {
            if $0.date == $1.date {
                return $0.kind.rawValue < $1.kind.rawValue
            }
            return $0.date < $1.date
        })
    }

    static func getEvents(interval: DateInterval,
                          coordinates: GeographicCoordinates,
                          event: SolunarEventKind,
                          results: inout [SolunarEvent]) {
        guard let calculator = event.calculator() else { return }

        for date in calculator.calculate(interval: interval, coordinates: coordinates) {
            results.append(SolunarEvent(date: date, kind: event, coordinates: coordinates))
        }
    }

    public static func nextEvent(of kinds: [SolunarEventKind],
                                 from date: Date,
                                 coordinates: CLLocationCoordinate2D,
                                 within days: Int = 400) -> SolunarEvent? {
        let secondsPerDay: TimeInterval = 86400
        let limit = date.addingTimeInterval(Double(days) * secondsPerDay)
        var start = date
        var length = secondsPerDay

        while start < limit {
            let end = min(start.addingTimeInterval(length), limit)
            let events = getEvents(interval: DateInterval(start: start, end: end), coordinates: coordinates, events: kinds)
            if let event = events.first {
                return event
            }
            start = end
            length *= 2
        }
        return nil
    }

    public static func nights(from date: Date,
                              coordinates: CLLocationCoordinate2D,
                              count: Int,
                              within days: Int = 400) -> [DateInterval] {
        intervals(opening: .sunset, closing: .sunrise, from: date, coordinates: coordinates, count: count, within: days)
    }

    public static func darkness(from date: Date,
                                coordinates: CLLocationCoordinate2D,
                                count: Int,
                                within days: Int = 400) -> [DateInterval] {
        intervals(opening: .astronomicalDuskEnd, closing: .astronomicalDawnStart, from: date, coordinates: coordinates, count: count, within: days)
    }

    public static func intervals(opening: SolunarEventKind,
                                 closing: SolunarEventKind,
                                 from date: Date,
                                 coordinates: CLLocationCoordinate2D,
                                 count: Int,
                                 within days: Int = 400) -> [DateInterval] {
        guard count > 0, days > 0 else { return [] }

        let secondsPerDay: TimeInterval = 86400
        let limit = Double(days) * secondsPerDay
        var span = min(Double(count + 1) * secondsPerDay, limit)

        while true {
            let window = DateInterval(start: date, duration: span)
            var found: [DateInterval] = []
            for interval in intervals(opening: opening, closing: closing, in: window, coordinates: coordinates) where interval.end > date {
                found.append(interval)
            }
            if found.count >= count || span >= limit {
                return Array(found.prefix(count))
            }
            span = min(span * 2, limit)
        }
    }

    public static func intervals(opening: SolunarEventKind,
                                 closing: SolunarEventKind,
                                 in interval: DateInterval,
                                 coordinates: CLLocationCoordinate2D) -> [DateInterval] {
        guard opening != closing else { return [] }

        let kinds = [opening, closing]
        var pendingOpen: Date?
        if let previous = previousEvent(of: kinds, before: interval.start, coordinates: coordinates), previous.kind == opening {
            pendingOpen = previous.date
        }

        var results: [DateInterval] = []
        for event in getEvents(interval: interval, coordinates: coordinates, events: kinds) {
            if event.kind == opening {
                pendingOpen = event.date
            } else if let start = pendingOpen {
                results.append(DateInterval(start: start, end: event.date))
                pendingOpen = nil
            }
        }

        if let start = pendingOpen,
           let next = nextEvent(of: kinds, from: interval.end, coordinates: coordinates),
           next.kind == closing {
            results.append(DateInterval(start: start, end: next.date))
        }
        return results
    }

    static func previousEvent(of kinds: [SolunarEventKind],
                              before date: Date,
                              coordinates: CLLocationCoordinate2D,
                              within days: Int = 400) -> SolunarEvent? {
        let secondsPerDay: TimeInterval = 86400
        let limit = date.addingTimeInterval(-Double(days) * secondsPerDay)
        var end = date
        var length = secondsPerDay

        while end > limit {
            let start = max(end.addingTimeInterval(-length), limit)
            let events = getEvents(interval: DateInterval(start: start, end: end), coordinates: coordinates, events: kinds)
            if let event = events.last {
                return event
            }
            end = start
            length *= 2
        }
        return nil
    }

    public static func crossings(of body: CelestialBody,
                                 altitude: Measurement<UnitAngle>,
                                 in interval: DateInterval,
                                 coordinates: CLLocationCoordinate2D) -> [Crossing] {
        let geoCoordinates = GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude))
        return CrossingFinder.crossings(of: body,
                                        altitude: altitude.converted(to: .degrees).value,
                                        in: interval,
                                        for: geoCoordinates)
    }

    public static func position(of body: CelestialBody,
                                at date: Date,
                                coordinates: CLLocationCoordinate2D) -> CelestialPosition {
        let geoCoordinates = GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude))
        return body.position(at: date, for: geoCoordinates)
    }

    public static func visibility(of body: CelestialBody,
                                  on day: DateInterval,
                                  coordinates: CLLocationCoordinate2D) -> Visibility {
        let geoCoordinates = GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude))
        let crossings = CrossingFinder.crossings(of: body, altitude: body.horizonAltitude, in: day, for: geoCoordinates)
        guard crossings.isEmpty else { return .crossesHorizon }

        let altitude = body.position(at: day.start, for: geoCoordinates).altitudeInDegrees
        return body.horizonState(at: altitude) == .risen ? .alwaysUp : .alwaysDown
    }
}
