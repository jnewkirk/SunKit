public struct SolunarStatus: Sendable {
    public let magicHour: MagicHour?
    public let moonIllumination: Double
    public let moonPhase: LunarPhase
    public let moonState: LunarState
    public let moonAzimuthAngleInDegrees: Double
    public let moonAltitudeInDegrees: Double
    public let solarState: SolarState
    public let galacticCenterState: LunarState
    public let sunAzimuthAngleInDegrees: Double
    public let sunAltitudeInDegrees: Double
}
