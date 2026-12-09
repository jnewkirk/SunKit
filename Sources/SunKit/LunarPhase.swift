import Foundation
import SwiftAA

public enum LunarPhase: String, CaseIterable, Sendable, Codable {
    case new = "New Moon"
    case waningCrescent = "Waning Crescent"
    case lastQuarter = "Last Quarter"
    case waningGibbous = "Waning Gibbous"
    case full = "Full Moon"
    case waxingGibbous = "Waxing Gibbous"
    case firstQuarter = "First Quarter"
    case waxingCrescent = "Waxing Crescent"
    
    internal static func current(julianDay: JulianDay) -> LunarPhase {
        let synodicMonth = 29.53058867

        let searchMoon = Moon(julianDay: julianDay - 15)
        
        let newMoonTime = searchMoon.time(of: .newMoon, mean: false)
        let firstQuarterTime = searchMoon.time(of: .firstQuarter, mean: false)
        let fullMoonTime = searchMoon.time(of: .fullMoon, mean: false)
        let lastQuarterTime = searchMoon.time(of: .lastQuarter, mean: false)
        
        let newDistance = abs(julianDay.value - newMoonTime.value)
        let firstDistance = abs(julianDay.value - firstQuarterTime.value)
        let fullDistance = abs(julianDay.value - fullMoonTime.value)
        let lastDistance = abs(julianDay.value - lastQuarterTime.value)
        
        let majorThreshold = synodicMonth * 0.02
        let quarterThreshold = synodicMonth * 0.05
        
        if newDistance <= majorThreshold {
            return .new
        }
        if fullDistance <= majorThreshold {
            return .full
        }
        if firstDistance <= quarterThreshold {
            return .firstQuarter
        }
        if lastDistance <= quarterThreshold {
            return .lastQuarter
        }
        
        let phases: [(phase: LunarPhase, time: Double)] = [
            (.new, newMoonTime.value),
            (.firstQuarter, firstQuarterTime.value),
            (.full, fullMoonTime.value),
            (.lastQuarter, lastQuarterTime.value)
        ]
        
        let pastPhases = phases.filter { $0.time <= julianDay.value }
        guard let mostRecentPhase = pastPhases.max(by: { $0.time < $1.time }) else {
            return .waningCrescent
        }
        
        switch mostRecentPhase.phase {
        case .new:
            return .waxingCrescent
        case .firstQuarter:
            return .waxingGibbous
        case .full:
            return .waningGibbous
        case .lastQuarter:
            return .waningCrescent
        default:
            return .waxingCrescent
        }
    }
}
