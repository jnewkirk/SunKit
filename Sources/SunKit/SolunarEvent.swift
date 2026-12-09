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

    internal init(date: Date, kind: SolunarEventKind, coordinates: GeographicCoordinates) {
        self.date = date
        self.kind = kind

        let body: CelestialBody
        switch kind {
        case .moonrise, .moonTransit, .moonset,
             .newMoon, .firstQuarter, .fullMoon, .lastQuarter:
            body = .moon

        case .galacticCenterRise, .galacticCenterTransit, .galacticCenterSet:
            body = .galacticCenter

        default:
            body = .sun
        }

        let position = body.position(at: date, for: coordinates)
        self.azimuthAngleInDegrees = position.azimuthAngleInDegrees
        self.altitudeInDegrees = position.altitudeInDegrees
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
