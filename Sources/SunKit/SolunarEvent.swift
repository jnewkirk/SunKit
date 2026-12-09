import CoreLocation
import Foundation
import SwiftAA

public struct SolunarEvent : Codable, Sendable {
    public let date: Date
    public let kind: SolunarEventKind
    public let azimuthAngleInDegrees: Double
    public let altitudeInDegrees: Double

    public var azimuth: Measurement<UnitAngle> {
        Measurement(value: azimuthAngleInDegrees, unit: .degrees)
    }

    public var altitude: Measurement<UnitAngle> {
        Measurement(value: altitudeInDegrees, unit: .degrees)
    }

    public init(date: Date, kind: SolunarEventKind, coordinates: CLLocationCoordinate2D) {
        self.init(date: date, kind: kind, coordinates: GeographicCoordinates(CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude)))
    }

    @available(*, deprecated, renamed: "init(date:kind:coordinates:)")
    public init(_ date: Date, _ kind: SolunarEventKind, _ coordinates: CLLocationCoordinate2D) {
        self.init(date: date, kind: kind, coordinates: coordinates)
    }

    internal init(date: Date, kind: SolunarEventKind, coordinates: GeographicCoordinates) {
        self.date = date
        self.kind = kind

        let julianDay = JulianDay(self.date)

        let equatorialCoordinates: EquatorialCoordinates
        switch kind {
        case .moonrise, .moonApex, .moonset,
             .newMoon, .firstQuarter, .fullMoon, .lastQuarter:
            equatorialCoordinates = Moon(julianDay: julianDay).equatorialCoordinates

        case .galacticCenterRise, .galacticCenterApex, .galacticCenterSet:
            equatorialCoordinates = Constant.precessedGalacticCenter(on: julianDay)

        default:
            equatorialCoordinates = Sun(julianDay: julianDay).equatorialCoordinates
        }

        let horizontalCoordinates = equatorialCoordinates.makeHorizontalCoordinates(
            for: coordinates,
            at: julianDay
        )

        self.azimuthAngleInDegrees = horizontalCoordinates.northBasedAzimuth.value
        self.altitudeInDegrees = horizontalCoordinates.altitude.value
    }
}

extension SolunarEvent : Equatable {
    public static func == (lhs: SolunarEvent, rhs: SolunarEvent) -> Bool {
        lhs.date == rhs.date && lhs.kind == rhs.kind
    }
}

extension SolunarEvent : Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(date)
        hasher.combine(kind)
    }
}

extension SolunarEvent : Identifiable {
    public var id: SolunarEvent { self }
}
