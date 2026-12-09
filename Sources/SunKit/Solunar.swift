import Foundation
import CoreLocation
import SwiftAA

public struct Solunar {
    public static func current(date: Date, coordinates: CLLocationCoordinate2D) -> SolunarStatus {
        let geoCoordinates = GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude))
        let julianDay = JulianDay(date)

        let sun = Sun(julianDay: julianDay)
        let sunEquatorialCoordinates = sun.equatorialCoordinates
        let sunHorizontalCoordinates = sunEquatorialCoordinates.makeHorizontalCoordinates(
            for: geoCoordinates,
            at: julianDay
        )
        let sunAltitude = sunHorizontalCoordinates.altitude.value

        let moon = Moon(julianDay: julianDay)
        let moonEquatorialCoordinates = moon.equatorialCoordinates
        let moonHorizontalCoordinates = moonEquatorialCoordinates.makeHorizontalCoordinates(
            for: geoCoordinates,
            at: julianDay
        )
        let moonAltitude = moonHorizontalCoordinates.altitude.value
        let moonState: LunarState = moonAltitude > 0 ? .risen : .set

        let galacticCenterEquatorialCoordinates = Constant.precessedGalacticCenter(on: julianDay)
        let galacticCenterHorizontalCoordinates = galacticCenterEquatorialCoordinates.makeHorizontalCoordinates(
            for: geoCoordinates,
            at: julianDay
        )
        let galacticCenterAltitude = galacticCenterHorizontalCoordinates.altitude.value
        let galacticCenterState: LunarState = galacticCenterAltitude > -0.5667 ? .risen : .set

        let moonIllumination = moon.illuminatedFraction()
        let lunarPhase = LunarPhase.current(julianDay: julianDay)

        return SolunarStatus(
            magicHour: MagicHour.from(altitude: sunAltitude),
            moonIllumination: moonIllumination,
            moonPhase: lunarPhase,
            moonState: moonState,
            moonAzimuthAngleInDegrees: moonHorizontalCoordinates.northBasedAzimuth.value,
            moonAltitudeInDegrees: moonAltitude,
            solarState: SolarState.from(altitude: sunAltitude),
            galacticCenterState: galacticCenterState,
            sunAzimuthAngleInDegrees: sunHorizontalCoordinates.northBasedAzimuth.value,
            sunAltitudeInDegrees: sunAltitude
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

    public static func nextSunrise(date: Date, coordinates: CLLocationCoordinate2D) -> SolunarEvent {
        nextSolarEvent(.sunrise, date: date, coordinates: coordinates)
    }

    public static func nextSunset(date: Date, coordinates: CLLocationCoordinate2D) -> SolunarEvent {
        nextSolarEvent(.sunset, date: date, coordinates: coordinates)
    }

    private static func nextSolarEvent(_ kind: SolunarEventKind, date: Date, coordinates: CLLocationCoordinate2D) -> SolunarEvent {
        let definingAltitude = kind.definingAltitude
        var current = date

        while true {
            let interval = DateInterval(start: current, end: current.add(days: 1))

            let crossingPossible: Bool
            if let definingAltitude {
                crossingPossible = sunCanCrossAltitude(definingAltitude, latitude: coordinates.latitude, interval: interval)
            } else {
                crossingPossible = true
            }

            if crossingPossible {
                let events = getEvents(interval: interval, coordinates: coordinates, events: [kind])
                if let event = events.first {
                    return event
                }
            }

            current = current.add(days: 1)
        }
    }

    static func sunCanCrossAltitude(_ altitude: Double, latitude: Double, interval: DateInterval) -> Bool {
        let margin = 0.05
        let phi = latitude * .pi / 180
        let sinAltitude = sin(altitude * .pi / 180)

        func canCross(at date: Date) -> Bool {
            let declination = Sun(julianDay: JulianDay(date)).equatorialCoordinates.delta.value * .pi / 180
            let denominator = cos(phi) * cos(declination)
            guard abs(denominator) > 1e-9 else {
                return true
            }
            let cosH = (sinAltitude - sin(phi) * sin(declination)) / denominator
            return abs(cosH) <= 1 + margin
        }

        return canCross(at: interval.start) || canCross(at: interval.end)
    }
}
