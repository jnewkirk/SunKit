import Foundation
import SwiftAA

struct MoonPhaseCalculator : SolunarCalculator {
    private init(_ kind: SolunarEventKind) {
        self.kind = kind
    }

    let kind: SolunarEventKind

    public static let newMoon: MoonPhaseCalculator = MoonPhaseCalculator(.newMoon)
    public static let firstQuarter: MoonPhaseCalculator = MoonPhaseCalculator(.firstQuarter)
    public static let fullMoon: MoonPhaseCalculator = MoonPhaseCalculator(.fullMoon)
    public static let lastQuarter: MoonPhaseCalculator = MoonPhaseCalculator(.lastQuarter)

    func calculate(interval: DateInterval, coordinates: GeographicCoordinates) -> [Date] {
        var dates: [Date] = []
        // A phase up to half a minute before the start can round into the interval.
        var searchStart = interval.start.addingTimeInterval(-30)
        while searchStart < interval.end {
            let date = Moon(julianDay: JulianDay(searchStart)).time(of: moonPhase, mean: false).date
            let minute = date.toNearestMinute()
            if minute >= interval.end {
                break
            }
            if minute >= interval.start {
                dates.append(minute)
            }
            searchStart = date.addingTimeInterval(5 * 60)
        }
        return dates
    }

    var moonPhase: MoonPhase {
        switch kind {
        case .newMoon:
            return .newMoon
        case .firstQuarter:
            return .firstQuarter
        case .fullMoon:
            return .fullMoon
        default:
            return .lastQuarter
        }
    }
}
