import XCTest
@testable import KiteCore

/// WHE-306: the favourites screen scores the rider's chosen spots wherever they are: no drive
/// limit, no continent or island filter, no distance penalty.
final class AnyDistanceTests: XCTestCase {
    let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
    let barcelona = Coordinate(latitude: 41.39, longitude: 2.17)

    func spot(_ id: String, _ lat: Double, _ lon: Double, island: String? = nil) -> Spot {
        var s = Spot(id: id, name: id, latitude: lat, longitude: lon, seaFacingDeg: 180)
        s.island = island
        return s
    }

    func search(_ spots: [Spot], anyDistance: Bool) async throws -> SearchResult {
        let r = Recommender(spots: spots, forecast: FakeForecast { _ in 16 },
                            driveTime: StraightLineDriveTime(), confidence: nil)
        var req = SearchRequest(origin: barcelona, maxDriveMinutes: 60, day: "2026-10-02", slot: .fullDay,
                                intensity: nil, distanceMatters: false)
        req.anyDistance = anyDistance
        return try await r.search(req, profile: rider, today: "2026-10-01")
    }

    func testFarAndOverseasSpotsAreScored() async throws {
        let spots = [spot("castelldefels", 41.26, 1.98),
                     spot("tarifa", 36.01, -5.60),                       // 10 h drive
                     spot("dakhla", 23.71, -15.94),                      // Africa
                     spot("mallorca", 39.60, 3.10, island: "mallorca")]  // ferry
        let near = try await search(spots, anyDistance: false)
        XCTAssertEqual(near.recommendations.map(\.spot.id), ["castelldefels"])

        let all = try await search(spots, anyDistance: true)
        XCTAssertEqual(Set(all.recommendations.map(\.spot.id)), ["castelldefels", "tarifa", "dakhla", "mallorca"])
        XCTAssertTrue(all.recommendations.allSatisfy { $0.distanceFactor == 1 })
        XCTAssertTrue(all.excluded.isEmpty)
    }
}
