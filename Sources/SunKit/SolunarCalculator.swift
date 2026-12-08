import Foundation
import SwiftAA

protocol SolunarCalculator : Sendable {
    /// Every event of this kind whose time, rounded to the minute, satisfies
    /// interval.start <= time < interval.end.
    func calculate(interval: DateInterval, coordinates: GeographicCoordinates) -> [Date]
}
