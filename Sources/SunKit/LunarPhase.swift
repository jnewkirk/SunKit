import Foundation

public enum LunarPhase: String, CaseIterable, Sendable, Codable {
    case new
    case waningCrescent
    case lastQuarter
    case waningGibbous
    case full
    case waxingGibbous
    case firstQuarter
    case waxingCrescent

    public var name: String {
        switch self {
        case .new:
            return "New Moon"
        case .waningCrescent:
            return "Waning Crescent"
        case .lastQuarter:
            return "Last Quarter"
        case .waningGibbous:
            return "Waning Gibbous"
        case .full:
            return "Full Moon"
        case .waxingGibbous:
            return "Waxing Gibbous"
        case .firstQuarter:
            return "First Quarter"
        case .waxingCrescent:
            return "Waxing Crescent"
        }
    }

    public init?(kind: SolunarEventKind) {
        switch kind {
        case .newMoon:
            self = .new
        case .firstQuarter:
            self = .firstQuarter
        case .fullMoon:
            self = .full
        case .lastQuarter:
            self = .lastQuarter
        default:
            return nil
        }
    }

    public static func current(at date: Date, on day: DateInterval) -> LunarPhase {
        if let principal = nextPrincipalPhase(in: day) {
            return principal
        }

        let search = DateInterval(start: date, duration: 10 * 86400)
        switch nextPrincipalPhase(in: search) {
        case .firstQuarter:
            return .waxingCrescent
        case .full:
            return .waxingGibbous
        case .lastQuarter:
            return .waningGibbous
        default:
            return .waningCrescent
        }
    }

    private static func nextPrincipalPhase(in interval: DateInterval) -> LunarPhase? {
        var earliest: Date?
        var phase: LunarPhase?
        for kind in SolunarEventKind.moonPhaseEvents {
            guard let date = MoonPhaseCalculator.dates(of: kind, in: interval).first else { continue }
            if let current = earliest, current <= date {
                continue
            }
            earliest = date
            phase = LunarPhase(kind: kind)
        }
        return phase
    }
}
