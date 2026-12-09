import Foundation
import CoreLocation

struct Constant {
    static let locationDescriptorsDataFile = "locationDescriptors"
    static let testSolarDataFile = "testSolarData"
    static let testSolunarDataFile = "testSolunarData"
    static let testLunarDataFile = "testLunarData"
    static let sunReferenceDataFile = "sunReference"
    static let testDataFolder = "TestData"
    static let regenerateTestDataVariable = "SUNKIT_REGENERATE_TEST_DATA"

    static let alienThrone = CLLocationCoordinate2D(latitude: 36.148817, longitude: -107.980578)
    static let cupertino = CLLocationCoordinate2D(latitude: 37.322998, longitude: -122.032181)
    static let longyearbyen = CLLocationCoordinate2D(latitude: 78.22, longitude: 15.63)
    static let anchorage = CLLocationCoordinate2D(latitude: 61.218056, longitude: -149.900284)
    static let puyallup = CLLocationCoordinate2D(latitude: 47.099, longitude: -122.256)
    static let bend = CLLocationCoordinate2D(latitude: 44.0582, longitude: -121.3153)
    static let mcMurdo = CLLocationCoordinate2D(latitude: -77.846, longitude: 166.676)
    
    static let utcTimezone = TimeZone(identifier: "UTC")!
    static let pacificTimeZone = TimeZone(identifier: "America/Los_Angeles")!
    static let longyearbyenTimeZone = TimeZone(identifier: "Arctic/Longyearbyen")!
    static let mountainTimeZone = TimeZone(identifier: "America/Denver")!
    static let alaskaTimeZone = TimeZone(identifier: "America/Anchorage")
    static let kathmanduTimeZone = TimeZone(identifier: "Asia/Kathmandu")!
}
