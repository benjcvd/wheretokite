import XCTest
@testable import KiteCore

/// WHE-151: a start point far from every spot (App Review tests from the US) is flagged as
/// outside the coverage, so the app explains instead of showing a bare empty list.
final class CoverageTests: XCTestCase {
    let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
    let tarifa: Spot = {
        var s = Spot(id: "tarifa", name: "Tarifa", latitude: 36.01, longitude: -5.60, seaFacingDeg: 180)
        s.country = "ES"
        return s
    }()

    func search(from origin: Coordinate, drive: Double = 60, spots: [Spot]? = nil) async throws -> SearchResult {
        let r = Recommender(spots: spots ?? [tarifa], forecast: FakeForecast { _ in 16 },
                            driveTime: StraightLineDriveTime(), confidence: nil)
        let req = SearchRequest(origin: origin, maxDriveMinutes: drive, day: "2026-10-02", slot: .fullDay,
                                intensity: nil, distanceMatters: false)
        return try await r.search(req, profile: rider, today: "2026-10-01")
    }

    func testStartInAmericaIsOutsideCoverage() async throws {
        let result = try await search(from: Coordinate(latitude: 37.33, longitude: -122.03))   // Cupertino
        XCTAssertTrue(result.recommendations.isEmpty)
        XCTAssertTrue(result.outsideCoverage)
        XCTAssertGreaterThan(result.nearestSpotKm ?? 0, 9000)
        XCTAssertEqual(result.coverage, [.europe])
    }

    /// WHE-255: the message lists what the catalogue covers, so a new country shows up in it
    /// with the catalogue, not with an app release. Europe first, then countries by size.
    func testCoverageAreasFollowTheCatalogue() {
        func s(_ id: String, _ country: String?) -> Spot {
            var spot = Spot(id: id, name: id, latitude: 0, longitude: 0, seaFacingDeg: 0)
            spot.country = country
            return spot
        }
        XCTAssertEqual(CoverageArea.areas(of: [s("a", "FR"), s("b", "ES"), s("c", "MA"), s("d", "tr")]),
                       [.europe, .country("MA")])
        XCTAssertEqual(CoverageArea.areas(of: [s("a", "FR"), s("b", "MA"), s("c", "US"), s("d", "US"), s("e", nil)]),
                       [.europe, .country("US"), .country("MA")])
        XCTAssertEqual(CoverageArea.areas(of: [s("a", "BR")]), [.country("BR")])
        XCTAssertEqual(CoverageArea.areas(of: []), [])
    }

    /// WHE-315: outside Europe a country is named with its regions when there are few, so a
    /// Californian isn't told "United States" is covered when only the Outer Banks are.
    func testCoverageNamesTheRegionsOfAPartlyCoveredCountry() {
        func s(_ country: String, _ region: String?) -> Spot {
            var spot = Spot(id: UUID().uuidString, name: "x", latitude: 0, longitude: 0, seaFacingDeg: 0)
            spot.country = country
            spot.region = region
            return spot
        }
        let au = ["Queensland", "Queensland", "Perth", "Melbourne", "Sydney"].map { s("AU", $0) }
        let areas = CoverageArea.areas(of: [s("FR", "Bretagne"), s("FR", "Var")] + au
            + [s("US", "Outer Banks NC"), s("US", "Outer Banks NC"), s("EG", "Red Sea"), s("EG", "Red Sea"),
               s("EG", "Sinai"), s("MX", "Yucatán"), s("MX", nil)])
        XCTAssertEqual(areas, [.europe,
                               .country("AU"),                                  // 4 regions: name the country
                               .country("EG", regions: ["Red Sea", "Sinai"]),   // most spots first
                               .country("MX"),                                  // a spot without a region
                               .country("US", regions: ["Outer Banks NC"])])
    }

    /// A rider on the Outer Banks with US spots in the catalogue gets results, not the coverage message.
    func testStartNearNewCountryIsCovered() async throws {
        var capeHatteras = Spot(id: "us-hatteras", name: "Cape Hatteras", latitude: 35.25, longitude: -75.53, seaFacingDeg: 90)
        capeHatteras.country = "US"
        let result = try await search(from: Coordinate(latitude: 35.9, longitude: -75.6), drive: 120,
                                      spots: [tarifa, capeHatteras])
        XCTAssertFalse(result.outsideCoverage)
        XCTAssertEqual(result.recommendations.map(\.spot.id), ["us-hatteras"])
    }

    func testEmptyListInsideCoverageIsNotFlagged() async throws {
        // Seville, ~180 km from Tarifa: nothing within 30 min, but that's a drive-time problem.
        let result = try await search(from: Coordinate(latitude: 37.39, longitude: -5.98), drive: 30)
        XCTAssertTrue(result.recommendations.isEmpty)
        XCTAssertFalse(result.outsideCoverage)
    }

    func testResultsAreNeverFlagged() async throws {
        let result = try await search(from: Coordinate(latitude: 36.05, longitude: -5.65))
        XCTAssertFalse(result.recommendations.isEmpty)
        XCTAssertFalse(result.outsideCoverage)
    }

    func testEmptyCatalogueIsOutsideCoverage() async throws {
        let result = try await search(from: Coordinate(latitude: 36.05, longitude: -5.65), spots: [])
        XCTAssertNil(result.nearestSpotKm)
        XCTAssertTrue(result.outsideCoverage)
    }
}
