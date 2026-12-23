import XCTest
@testable import KiteCore

/// WHE-27: launches of the same beach fold under the best one on the results list.
final class NearbyGroupsTests: XCTestCase {
    let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
    let origin = Coordinate(latitude: 41.39, longitude: 2.17)

    func spot(_ id: String, _ lat: Double, _ lon: Double, facing: Double = 180, water: String? = nil) -> Spot {
        var s = Spot(id: id, name: id, latitude: lat, longitude: lon, seaFacingDeg: facing)
        s.waterType = water
        return s
    }

    func recs(_ spots: [Spot]) async throws -> [SpotRecommendation] {
        let r = Recommender(spots: spots, forecast: FakeForecast { _ in 16 },
                            driveTime: StraightLineDriveTime(), confidence: nil)
        var req = SearchRequest(origin: origin, maxDriveMinutes: 60, day: "2026-10-02", slot: .fullDay,
                                intensity: nil, distanceMatters: false)
        req.anyDistance = true
        return try await r.search(req, profile: rider, today: "2026-10-01").recommendations
    }

    func testSameBeachRule() {
        let a = spot("a", 41.0, 2.0)
        XCTAssertTrue(NearbyGroups.sameBeach(a, spot("b", 41.02, 2.0)))                 // 2.2 km
        XCTAssertFalse(NearbyGroups.sameBeach(a, spot("far", 41.04, 2.0)))              // 4.4 km
        XCTAssertFalse(NearbyGroups.sameBeach(a, spot("turned", 41.01, 2.0, facing: 220)))
        XCTAssertFalse(NearbyGroups.sameBeach(a, spot("lagoon", 41.01, 2.0, water: "lagoon")))
        XCTAssertTrue(NearbyGroups.sameBeach(a, spot("sea", 41.01, 2.0, water: "sea"))) // nil = sea
        var user = spot("user-1", 41.01, 2.0); user.source = "user"
        XCTAssertFalse(NearbyGroups.sameBeach(a, user))
        var lake = spot("lake", 41.01, 2.0); lake.waterSectorDeg = 360
        XCTAssertFalse(NearbyGroups.sameBeach(a, lake))
    }

    func testGroupsJoinTheLeadOnlyAndKeepRankOrder() async throws {
        // A straight coast, 2 km between launches: b joins a, c is 4 km from a so it leads its own group.
        let list = try await recs([spot("a", 41.0, 2.0), spot("b", 41.018, 2.0), spot("c", 41.036, 2.0),
                                   spot("other", 41.0, 2.0, facing: 90)])
        let groups = NearbyGroups.group(list)
        XCTAssertEqual(groups.reduce(0) { $0 + 1 + $1.nearby.count }, list.count)   // nothing lost
        for g in groups {
            for n in g.nearby { XCTAssertTrue(NearbyGroups.sameBeach(g.lead.spot, n.spot)) }
        }
        let other = try XCTUnwrap(groups.first { $0.lead.id == "other" })
        XCTAssertTrue(other.nearby.isEmpty)
        XCTAssertLessThan(groups.count, list.count)
    }

    func testSameBeachLaunchesFoldInTheCatalogue() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../Data/spots.json")
        let spots = try JSONDecoder().decode(SpotCatalog.self, from: Data(contentsOf: url)).spots
        func s(_ id: String) throws -> Spot { try XCTUnwrap(spots.first { $0.id == id }, id) }
        XCTAssertTrue(NearbyGroups.sameBeach(try s("gb-hayle-the-bluff"), try s("gb-gwithian")))
        // Tarifa's launches are 4-5 km apart: riders pick them by name, they stay separate rows.
        XCTAssertFalse(NearbyGroups.sameBeach(try s("es-tarifa-los-lances"), try s("es-tarifa-balneario")))
        XCTAssertTrue(NearbyGroups.sameBeach(try s("fr-la-grande-motte"), try s("fr-la-grande-motte-le-grand-travers")))
    }
}
