import Foundation
import SwiftAA

struct SolarCalculator : SolunarCalculator {
    private init(_ angle: Measurement<UnitAngle>, _ riseSet: RiseTransitSetState) {
        self.angle = angle
        self.riseSet = riseSet
    }

    let angle: Measurement<UnitAngle>
    let riseSet: RiseTransitSetState
    var degrees: Degree { Degree(angle.converted(to: .degrees).value) }

    func calculate(interval: DateInterval, coordinates: GeographicCoordinates) -> [Date] {
        switch riseSet {
        case .rise:
            return CrossingFinder.crossingDates(of: .sun, direction: .rising, altitude: degrees.value,
                                                in: interval, for: coordinates)
        case .set:
            return CrossingFinder.crossingDates(of: .sun, direction: .setting, altitude: degrees.value,
                                                in: interval, for: coordinates)
        case .transit:
            return CrossingFinder.transitDates(of: .sun, in: interval, for: coordinates)
        }
    }
}

extension SolarCalculator {
    internal static let goldenHour = Measurement<UnitAngle>(value: 6.0, unit: .degrees)
    internal static let official = Measurement<UnitAngle>(value: TwilightSunAltitude.upperLimbOnHorizonWithRefraction.rawValue.value, unit: .degrees)
    internal static let blueHour = Measurement<UnitAngle>(value: -4.0, unit: .degrees)
    internal static let civil = Measurement<UnitAngle>(value: TwilightSunAltitude.civilian.rawValue.value, unit: .degrees)
    internal static let nautical = Measurement<UnitAngle>(value: TwilightSunAltitude.nautical.rawValue.value, unit: .degrees)
    internal static let astronomical = Measurement<UnitAngle>(value: TwilightSunAltitude.astronomical.rawValue.value, unit: .degrees)
    
    public static let sunrise = SolarCalculator(Self.official, .rise)

    public static let solarNoon = SolarCalculator(Self.official, .transit)

    public static let sunset = SolarCalculator(Self.official, .set)
    
    public static let civilDawn = SolarCalculator(Self.civil, .rise)
    
    public static let civilDusk = SolarCalculator(Self.civil, .set)
    
    public static let nauticalDawn = SolarCalculator(Self.nautical, .rise)
    
    public static let nauticalDusk = SolarCalculator(Self.nautical, .set)
    
    public static let astronomicalDawn = SolarCalculator(Self.astronomical, .rise)
    
    public static let astronomicalDusk = SolarCalculator(Self.astronomical, .set)
    
    public static let blueHourEndDawn = SolarCalculator(Self.blueHour, .rise)
    
    public static let blueHourStartDusk = SolarCalculator(Self.blueHour, .set)
    
    public static let goldenHourEndDawn = SolarCalculator(Self.goldenHour, .rise)
    
    public static let goldenHourStartDusk = SolarCalculator(Self.goldenHour, .set)
}
