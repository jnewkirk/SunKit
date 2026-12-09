import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct SunReference: Codable, Sendable {
    let place: String
    let latitude: Double
    let longitude: Double
    let kind: SolunarEventKind
    let date: Date

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

extension SunReference {
    static func load() -> [SunReference] {
        guard let url = Bundle.module.url(forResource: Constant.sunReferenceDataFile, withExtension: "json") else {
            Issue.record("url is nil for \(Constant.sunReferenceDataFile).json")
            return []
        }

        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([SunReference].self, from: Data(contentsOf: url))
        } catch {
            Issue.record(error)
            return []
        }
    }
}
