import Foundation
import SwiftAA

struct LunarCalculator : SolunarCalculator {
    internal init(_ kind: SolunarEventKind) {
        self.kind = kind
    }

    let kind: SolunarEventKind

    static let refraction = 0.5667
    static let moonMeanSemidiameter = 0.2725 * 0.9507
    static let galacticCenterDefiningAltitude = -refraction
    static let moonDefiningAltitude = -(refraction + moonMeanSemidiameter)

    func calculate(interval: DateInterval, coordinates: GeographicCoordinates) -> [Date] {
        switch kind {
        case .moonrise:
            return CrossingFinder.crossingDates(of: .moon, direction: .rising,
                                                altitude: Self.moonDefiningAltitude, in: interval, for: coordinates)
        case .moonTransit:
            return CrossingFinder.transitDates(of: .moon, in: interval, for: coordinates)
        case .moonset:
            return CrossingFinder.crossingDates(of: .moon, direction: .setting,
                                                altitude: Self.moonDefiningAltitude, in: interval, for: coordinates)
        case .galacticCenterRise:
            return CrossingFinder.crossingDates(of: .galacticCenter, direction: .rising,
                                                altitude: Self.galacticCenterDefiningAltitude, in: interval, for: coordinates)
        case .galacticCenterTransit:
            return CrossingFinder.transitDates(of: .galacticCenter,
                                               minimumAltitude: Self.galacticCenterDefiningAltitude,
                                               in: interval, for: coordinates)
        case .galacticCenterSet:
            return CrossingFinder.crossingDates(of: .galacticCenter, direction: .setting,
                                                altitude: Self.galacticCenterDefiningAltitude, in: interval, for: coordinates)
        default:
            return []
        }
    }
}

extension LunarCalculator {
    public static let moonrise = LunarCalculator(.moonrise)
    public static let moonTransit = LunarCalculator(.moonTransit)
    public static let moonset = LunarCalculator(.moonset)
    public static let galacticCenterRise = LunarCalculator(.galacticCenterRise)
    public static let galacticCenterTransit = LunarCalculator(.galacticCenterTransit)
    public static let galacticCenterSet = LunarCalculator(.galacticCenterSet)
}
