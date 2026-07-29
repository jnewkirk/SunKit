import Foundation
import CoreLocation
import SwiftAA

public struct Solunar {
    public static func current(date: Date, coordinates: CLLocationCoordinate2D) -> SolunarStatus {
        let geoCoordinates = GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude))
        let julianDay = JulianDay(date)

        // Solar calculations
        let sun = Sun(julianDay: julianDay)
        let sunEquatorialCoordinates = sun.equatorialCoordinates
        let sunHorizontalCoordinates = sunEquatorialCoordinates.makeHorizontalCoordinates(
            for: geoCoordinates,
            at: julianDay
        )
        let sunAltitude = sunHorizontalCoordinates.altitude.value

        // Moon calculations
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

        var currentInterval = interval
        while true {
            if let date = calculator.calculate(interval: currentInterval, coordinates: coordinates) {
                results.append(SolunarEvent(date, event, coordinates))
                let newStart = date.add(minutes: 5)
                if newStart > currentInterval.end {
                    break
                }
                currentInterval = DateInterval(start: newStart, end: currentInterval.end)
            } else {
                break
            }
        }
    }

    private static func computeRiseSet(riseSet: RiseTransitSetState, degree: Degree, interval: DateInterval, coordinates: GeographicCoordinates) -> Date? {
        let intervalJulianDay = JulianDay(interval.start)

        return computeRiseSet(riseSet: riseSet, julianDay: intervalJulianDay, interval: interval, coordinates: coordinates, degree: degree)
    }

    private static func computeRiseSet(riseSet: RiseTransitSetState, julianDay: JulianDay, interval: DateInterval, coordinates: GeographicCoordinates, degree: Degree) -> Date? {
        let riseSetYesterday = Earth(julianDay: julianDay - 1).twilights(forSunAltitude: degree, coordinates: coordinates)
        let riseSetToday = Earth(julianDay: julianDay).twilights(forSunAltitude: degree, coordinates: coordinates)
        let riseSetTomorrow = Earth(julianDay: julianDay + 1).twilights(forSunAltitude: degree, coordinates: coordinates)

        if riseSet == .rise {
            return interval.inDateInterval(dates: [riseSetYesterday.riseTime?.date, riseSetToday.riseTime?.date, riseSetTomorrow.riseTime?.date])?.toNearestMinute()
        } else {
            return interval.inDateInterval(dates: [riseSetYesterday.setTime?.date, riseSetToday.setTime?.date, riseSetTomorrow.setTime?.date])?.toNearestMinute()
        }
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
        // Covers ~0.5° of declination slack at high latitudes; the declination moves
        // at most ~0.4°/day, so this is well over a full day of safety.
        let margin = 0.05
        let phi = latitude * .pi / 180
        let sinAltitude = sin(altitude * .pi / 180)

        func canCross(at date: Date) -> Bool {
            let declination = Sun(julianDay: JulianDay(date)).equatorialCoordinates.delta.value * .pi / 180
            let denominator = cos(phi) * cos(declination)
            guard abs(denominator) > 1e-9 else {
                // Degenerate geometry (e.g. the exact pole): fail open to the
                // precise computation rather than risk skipping a real event.
                return true
            }
            let cosH = (sinAltitude - sin(phi) * sin(declination)) / denominator
            return abs(cosH) <= 1 + margin
        }

        return canCross(at: interval.start) || canCross(at: interval.end)
    }
}
