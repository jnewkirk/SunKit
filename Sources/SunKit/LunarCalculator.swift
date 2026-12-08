import Foundation
import SwiftAA

struct LunarCalculator : SolunarCalculator {
    internal init(_ kind: SolunarEventKind) {
        self.kind = kind
    }

    let kind: SolunarEventKind

    static let galacticCenterDefiningAltitude = -0.5667
    static let moonDefiningAltitude = Moon.apparentRiseSetAltitude.value

    func calculate(interval: DateInterval, coordinates: GeographicCoordinates) -> [Date] {
        switch kind {
        case .moonrise:
            return CrossingFinder.crossingDates(of: .moon, direction: .rising,
                                                altitude: Self.moonDefiningAltitude, in: interval, for: coordinates)
        case .moonApex:
            return CrossingFinder.transitDates(of: .moon, in: interval, for: coordinates)
        case .moonset:
            return CrossingFinder.crossingDates(of: .moon, direction: .setting,
                                                altitude: Self.moonDefiningAltitude, in: interval, for: coordinates)
        case .galacticCenterRise:
            return CrossingFinder.crossingDates(of: .galacticCenter, direction: .rising,
                                                altitude: Self.galacticCenterDefiningAltitude, in: interval, for: coordinates)
        case .galacticCenterApex:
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
    public static let moonApex = LunarCalculator(.moonApex)
    public static let moonset = LunarCalculator(.moonset)
    public static let galacticCenterRise = LunarCalculator(.galacticCenterRise)
    public static let galacticCenterApex = LunarCalculator(.galacticCenterApex)
    public static let galacticCenterSet = LunarCalculator(.galacticCenterSet)
}
