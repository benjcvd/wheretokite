import XCTest
@testable import KiteCore

/// A side that dries out (Sotavento's lagoon, WHE-579): it counts only from its sea level up.
final class TidalSideTests: XCTestCase {
    private let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
    private let profile = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)

    /// As published by build_spots.py: the lagoon apart from `sides`.
    private func sotavento() throws -> Spot {
        try JSONDecoder().decode(Spot.self, from: Data("""
        {"id": "s", "name": "Sotavento", "latitude": 28.11559, "longitude": -14.2538, "seaFacingDeg": 131.3,
         "waterType": "sea", "sides": [{"name": "ocean side", "seaFacingDeg": 131.3, "waterType": "sea"}],
         "tidalSides": [{"name": "lagoon side", "seaFacingDeg": 309.5, "waterType": "lagoon", "minSeaLevelM": 0.55}]}
        """.utf8))
    }

    private func wind(_ hour: Int, from: Double = 355, level: Double?) -> HourlyWind {
        var w = HourlyWind(localTime: String(format: "2026-09-17T%02d:00", hour), speedKn: 16.5, gustKn: 20, directionDeg: from)
        w.seaLevelM = level
        return w
    }

    private struct Fixed: ForecastProvider {
        let hours: [HourlyWind]
        func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
            Dictionary(uniqueKeysWithValues: spots.map { ($0.id, DayForecast(day: day, hours: hours, utcOffsetSeconds: 3600)) })
        }
    }

    private func grade(_ levels: (Int) -> Double?) async throws -> SpotRecommendation? {
        let spot = try sotavento()
        let r = Recommender(spots: [spot], forecast: Fixed(hours: (0..<24).map { wind($0, level: levels($0)) }),
                            driveTime: StraightLineDriveTime(), confidence: nil)
        let request = SearchRequest(origin: spot.coordinate, maxDriveMinutes: 60, day: "2026-09-17", slot: .afternoon,
                                    intensity: nil, distanceMatters: false)
        return try await r.search(request, profile: profile, today: "2026-09-16").recommendations.first
    }

    func testLagoonCountsOnlyFromItsLevel() throws {
        let sides = try sotavento().allSides
        XCTAssertEqual(sides.map(\.name), ["ocean side", "lagoon side"])
        let full = scorer.score(wind(14, level: 0.55), sides: sides)
        XCTAssertGreaterThan(full.score, 0.9)
        XCTAssertEqual(full.side, "lagoon side")
        let dry = scorer.score(wind(14, level: 0.54), sides: sides)
        XCTAssertEqual(dry.score, 0)
        XCTAssertTrue(dry.flags.contains("tide too low"))
    }

    func testUnknownLevelLeavesTheLagoonOut() throws {
        let h = scorer.score(wind(14, level: nil), sides: try sotavento().allSides)
        XCTAssertEqual(h.score, 0)
        XCTAssertEqual(h.side, "ocean side")
        XCTAssertFalse(h.flags.contains("tide too low"))   // unknown, not low
        // Even alone, a side that dries out stays closed without a level.
        let alone = [SpotSide(name: "lagoon", seaFacingDeg: 309.5, minSeaLevelM: 0.55)]
        XCTAssertEqual(scorer.score(wind(14, level: nil), sides: alone).score, 0)
        XCTAssertGreaterThan(scorer.score(wind(14, level: 1), sides: alone).score, 0.9)
    }

    func testOceanSideWorksAtAnyTide() throws {
        for level in [nil, -1.2, 0.9] as [Double?] {
            let w = wind(14, from: 131, level: level)
            let h = scorer.score(w, sides: try sotavento().allSides)
            XCTAssertGreaterThan(h.score, 0.5)
            XCTAssertEqual(h.score, scorer.score(w, seaFacingDeg: 131.3).score, accuracy: 0.001)
            XCTAssertEqual(h.side, "ocean side")
        }
    }

    /// 17 Sep 2026: 17 kn from the north, high water at 0.22 m. Was 100, Go.
    func testSearchOnADryDay() async throws {
        let dry = try await grade { 0.22 - 0.1 * abs(Double($0) - 16) }
        XCTAssertEqual(dry?.finalScore, 0)
        XCTAssertEqual(dry.map { NoGoReason(problem: Recommender.mainProblem($0.hours)) }, .tide)
        let unknown = try await grade { _ in nil }
        XCTAssertEqual(unknown?.finalScore, 0)
        let spring = try await grade { 1.0 - 0.15 * abs(Double($0) - 14) }
        XCTAssertGreaterThanOrEqual(spring?.finalScore ?? 0, 90)
        XCTAssertEqual(spring?.window?.end, 18)   // 17:00 is the last hour at 0.55 m
    }

    func testModelChanceFollowsTheLevel() throws {
        let sides = try sotavento().allSides
        let models = ["a", "b"].reduce(into: [String: [ModelWind]]()) { out, m in
            out[m] = (12..<18).map { ModelWind(hour: $0, speedKn: 17, directionDeg: 355) }
        }
        func chance(_ level: Double?) -> KiteChance? {
            scorer.kiteChance(models: models, sides: sides, hours: Set(12..<18),
                              seaLevels: level.map { l in Dictionary(uniqueKeysWithValues: (12..<18).map { ($0, l) }) } ?? [:],
                              leadDays: 1)
        }
        XCTAssertEqual(chance(0.9)?.outlook, .likely)
        XCTAssertEqual(chance(0.2)?.outlook, .unlikely)
        XCTAssertEqual(chance(nil)?.outlook, .unlikely)
    }

    func testSeaLevelIsFetchedAndTheMapStillShowsTheLagoon() throws {
        let spot = try sotavento()
        XCTAssertTrue(spot.needsSeaLevel)
        XCTAssertNil(spot.tide)
        XCTAssertEqual(MapWind.sectorKind(directionDeg: 355, sides: spot.allSides, scorer: scorer), .good)
    }
}
