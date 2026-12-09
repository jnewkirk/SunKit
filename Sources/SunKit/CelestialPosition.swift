import Foundation

public struct CelestialPosition: Hashable, Sendable {
    public let azimuthAngleInDegrees: Double
    public let altitudeInDegrees: Double

    public var azimuth: Measurement<UnitAngle> {
        Measurement(value: azimuthAngleInDegrees, unit: .degrees)
    }

    public var altitude: Measurement<UnitAngle> {
        Measurement(value: altitudeInDegrees, unit: .degrees)
    }
}
