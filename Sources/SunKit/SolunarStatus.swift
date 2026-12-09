public struct SolunarStatus: Sendable {
    public let magicHour: MagicHour?
    public let moonIllumination: Double
    public let moonState: HorizonState
    public let moonAzimuthAngleInDegrees: Double
    public let moonAltitudeInDegrees: Double
    public let solarState: SolarState
    public let galacticCenterState: HorizonState
    public let sunAzimuthAngleInDegrees: Double
    public let sunAltitudeInDegrees: Double
}
