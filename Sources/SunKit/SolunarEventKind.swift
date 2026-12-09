import Foundation
import SwiftAA

public enum SolunarEventKind: Int, Codable, Sendable, CaseIterable {
    case
    astronomicalDawnStart = 100,

    astronomicalDawnEnd = 200,
    nauticalDawnStart = 201,

    nauticalDawnEnd = 300,
    civilDawnStart = 301,
    blueHourDawnStart = 302,

    blueHourDawnEnd = 400,
    goldenHourDawnStart = 401,

    civilDawnEnd = 500,
    sunrise = 501,

    goldenHourDawnEnd = 600,

    solarNoon = 700,

    goldenHourDuskStart = 800,

    sunset = 900,
    civilDuskStart = 901,

    goldenHourDuskEnd = 1000,
    blueHourDuskStart = 1001,

    blueHourDuskEnd = 1100,
    civilDuskEnd = 1101,
    nauticalDuskStart = 1102,

    nauticalDuskEnd = 1200,
    astronomicalDuskStart = 1201,

    astronomicalDuskEnd = 1300,

    moonrise = 2000,

    moonTransit = 2100,

    moonset = 2200,

    galacticCenterRise = 2300,

    galacticCenterTransit = 2400,

    galacticCenterSet = 2500,

    newMoon = 2600,

    firstQuarter = 2700,

    fullMoon = 2800,

    lastQuarter = 2900

    public var definingAltitude: Double? {
        switch self {
        case .astronomicalDawnStart:
            return SolarCalculator.astronomicalDawn.angle.value
        case .astronomicalDawnEnd, .nauticalDawnStart:
            return SolarCalculator.nauticalDawn.angle.value
        case .nauticalDawnEnd, .civilDawnStart, .blueHourDawnStart:
            return SolarCalculator.civilDawn.angle.value
        case .blueHourDawnEnd, .goldenHourDawnStart:
            return SolarCalculator.blueHourEndDawn.angle.value
        case .civilDawnEnd, .sunrise:
            return SolarCalculator.sunrise.angle.value
        case .goldenHourDawnEnd:
            return SolarCalculator.goldenHourEndDawn.angle.value
        case .goldenHourDuskStart:
            return SolarCalculator.goldenHourStartDusk.angle.value
        case .sunset, .civilDuskStart:
            return SolarCalculator.sunset.angle.value
        case .goldenHourDuskEnd, .blueHourDuskStart:
            return SolarCalculator.blueHourStartDusk.angle.value
        case .civilDuskEnd, .blueHourDuskEnd, .nauticalDuskStart:
            return SolarCalculator.civilDusk.angle.value
        case .nauticalDuskEnd, .astronomicalDuskStart:
            return SolarCalculator.nauticalDusk.angle.value
        case .astronomicalDuskEnd:
            return SolarCalculator.astronomicalDusk.angle.value
        case .moonrise, .moonset:
            return LunarCalculator.moonDefiningAltitude
        case .galacticCenterRise, .galacticCenterSet:
            return LunarCalculator.galacticCenterDefiningAltitude
        default:
            return nil
        }
    }
}

extension SolunarEventKind {
    func calculator() -> SolunarCalculator? {
        switch self {
        case .astronomicalDawnStart:
            return SolarCalculator.astronomicalDawn
        case .astronomicalDawnEnd, .nauticalDawnStart:
            return SolarCalculator.nauticalDawn
        case .nauticalDawnEnd, .civilDawnStart, .blueHourDawnStart:
            return SolarCalculator.civilDawn
        case .blueHourDawnEnd, .goldenHourDawnStart:
            return SolarCalculator.blueHourEndDawn
        case .civilDawnEnd, .sunrise:
            return SolarCalculator.sunrise
        case .goldenHourDawnEnd:
            return SolarCalculator.goldenHourEndDawn
        case .solarNoon:
            return SolarCalculator.solarNoon
        case .goldenHourDuskStart:
            return SolarCalculator.goldenHourStartDusk
        case .sunset, .civilDuskStart:
            return SolarCalculator.sunset
        case .goldenHourDuskEnd, .blueHourDuskStart:
            return SolarCalculator.blueHourStartDusk
        case .civilDuskEnd, .blueHourDuskEnd, .nauticalDuskStart:
            return SolarCalculator.civilDusk
        case .nauticalDuskEnd, .astronomicalDuskStart:
            return SolarCalculator.nauticalDusk
        case .astronomicalDuskEnd:
            return SolarCalculator.astronomicalDusk
        case .moonrise:
            return LunarCalculator.moonrise
        case .moonTransit:
            return LunarCalculator.moonTransit
        case .moonset:
            return LunarCalculator.moonset
        case .galacticCenterRise:
            return LunarCalculator.galacticCenterRise
        case .galacticCenterTransit:
            return LunarCalculator.galacticCenterTransit
        case .galacticCenterSet:
            return LunarCalculator.galacticCenterSet
        case .newMoon:
            return MoonPhaseCalculator.newMoon
        case .firstQuarter:
            return MoonPhaseCalculator.firstQuarter
        case .fullMoon:
            return MoonPhaseCalculator.fullMoon
        case .lastQuarter:
            return MoonPhaseCalculator.lastQuarter
        }
    }

    public static let solarEvents: [SolunarEventKind] = [
        .astronomicalDawnStart,
        .astronomicalDawnEnd,
        .nauticalDawnStart,
        .nauticalDawnEnd,
        .civilDawnStart,
        .blueHourDawnStart,
        .blueHourDawnEnd,
        .goldenHourDawnStart,
        .civilDawnEnd,
        .sunrise,
        .goldenHourDawnEnd,
        .solarNoon,
        .goldenHourDuskStart,
        .sunset,
        .goldenHourDuskEnd,
        .blueHourDuskStart,
        .civilDuskStart,
        .civilDuskEnd,
        .blueHourDuskEnd,
        .nauticalDuskStart,
        .nauticalDuskEnd,
        .astronomicalDuskStart,
        .astronomicalDuskEnd
    ]

    public static let lunarEvents: [SolunarEventKind] = [
        .moonrise,
        .moonTransit,
        .moonset
    ]

    public static let galacticEvents: [SolunarEventKind] = [
        .galacticCenterRise,
        .galacticCenterTransit,
        .galacticCenterSet
    ]

    public static let moonPhaseEvents: [SolunarEventKind] = [
        .newMoon,
        .firstQuarter,
        .fullMoon,
        .lastQuarter
    ]
}
