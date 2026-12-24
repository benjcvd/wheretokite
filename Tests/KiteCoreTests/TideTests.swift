import XCTest
@testable import KiteCore

final class TideTests: XCTestCase {
    let rules = ScoringRules()

    /// A semidiurnal tide: high water ~02:00 and ~14:25, 5 m range, like the Channel.
    func day(range: Double = 5) -> [HourlyWind] {
        (0..<24).map { h in
            var w = HourlyWind(localTime: String(format: "2026-10-06T%02d:00", h), speedKn: 18, gustKn: 21,
                               directionDeg: 225)
            w.seaLevelM = range / 2 * cos((Double(h) - 2) * 2 * .pi / 12.42)
            return w
        }
    }

    func testFactorWindows() {
        XCTAssertEqual(rules.tideFactor(rule: "high", f: 1), 1)
        XCTAssertEqual(rules.tideFactor(rule: "high", f: 0.2), 0)
        XCTAssertEqual(rules.tideFactor(rule: "low", f: 0.1), 1)
        XCTAssertEqual(rules.tideFactor(rule: "low", f: 0.9), 0)
        XCTAssertEqual(rules.tideFactor(rule: "not-low", f: 0.05), 0)
        XCTAssertEqual(rules.tideFactor(rule: "not-low", f: 0.5), 1)
        XCTAssertEqual(rules.tideFactor(rule: "mid", f: 0.5), 1)
        XCTAssertEqual(rules.tideFactor(rule: "mid", f: 0.98), 0)
        XCTAssertEqual(rules.tideFactor(rule: "high", f: 0.525), 0.5, accuracy: 0.01)   // ramp
    }

    func testHoursOutsideTheWindowScoreZero() {
        let d = day()
        let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
        let hours = d.map { scorer.score($0, seaFacingDeg: 180) }
        let tided = Recommender.applyTide("high", to: hours, day: d, rules: rules)
        // 14:00 is high water, 08:00 low water.
        XCTAssertEqual(tided[14].score, hours[14].score)
        XCTAssertEqual(tided[8].score, 0)
        XCTAssertTrue(tided[8].flags.contains("tide too low"))
        // Mediterranean: tide too small to matter, nothing changes.
        let flat = day(range: 0.2)
        XCTAssertEqual(Recommender.applyTide("high", to: hours, day: flat, rules: rules).map(\.score), hours.map(\.score))
        // No rule: nothing changes.
        XCTAssertEqual(Recommender.applyTide(nil, to: hours, day: d, rules: rules).map(\.score), hours.map(\.score))
    }

    func testSummary() {
        let s = Recommender.tideSummary(day(), rules: rules)
        XCTAssertEqual(s, "High 02:00, 14:25 · Low 08:12, 20:38")
        XCTAssertNil(Recommender.tideSummary(day(range: 0.2), rules: rules))
    }

    // MARK: Tide unknown (WHE-570)

    /// Steady 18 kn with a tide that is known, missing, or missing for one hour.
    private struct TideForecast: ForecastProvider {
        var level: @Sendable (Int) -> Double?
        func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
            let hours = (0..<24).map { h in
                var w = HourlyWind(localTime: day + String(format: "T%02d:00", h), speedKn: 18, gustKn: 21, directionDeg: 225)
                w.seaLevelM = level(h)
                return w
            }
            return Dictionary(uniqueKeysWithValues: spots.map { ($0.id, DayForecast(day: day, hours: hours)) })
        }
    }

    /// Real drive times, so the grade is worked out a second time (step 4 of the search).
    private struct RealDrive: DriveTimeProvider {
        func driveMinutes(from origin: Coordinate, to spots: [Spot]) async -> [String: Double] {
            Dictionary(uniqueKeysWithValues: spots.map { ($0.id, 20) })
        }
    }

    private let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
    private let request = SearchRequest(origin: Coordinate(latitude: 45, longitude: 0), maxDriveMinutes: 60,
                                        day: "2026-10-06", slot: .fullDay, intensity: nil, distanceMatters: false)

    private func spot(tide: String?) -> Spot {
        var s = Spot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 180)
        s.tide = tide
        return s
    }

    private func recommender(tide: String?, level: @escaping @Sendable (Int) -> Double?) -> Recommender {
        Recommender(spots: [spot(tide: tide)], forecast: TideForecast(level: level), driveTime: RealDrive(), confidence: nil)
    }

    func testUnknownTideIsNeverAGo() async throws {
        let noRule = try await recommender(tide: nil) { _ in nil }.search(request, profile: rider, today: "2026-10-06").recommendations[0]
        XCTAssertEqual(noRule.kiteVerdict, .go, "fixture must be a Go")
        XCTAssertFalse(noRule.tideUnchecked)

        let missing: [@Sendable (Int) -> Double?] = [{ _ in nil }, { $0 == 3 ? nil : sin(Double($0) / 2) }]
        for level in missing {
            let r = recommender(tide: "not-low", level: level)
            let rec = try await r.search(request, profile: rider, today: "2026-10-06").recommendations[0]
            XCTAssertFalse(rec.driveIsEstimate)
            XCTAssertTrue(rec.tideUnchecked)
            XCTAssertEqual(rec.finalScore, 69)
            XCTAssertEqual(rec.kiteVerdict, .worthATry)
            XCTAssertEqual(rec.scoreBeforeTide, noRule.finalScore)
            // The spot page's day strip agrees with the search.
            let strip = await r.outlook(for: rec, request: request, days: ["2026-10-07"], profile: rider, today: "2026-10-06")
            XCTAssertEqual(strip[0].recommendation?.finalScore, 69)
            XCTAssertEqual(strip[0].recommendation?.tideUnchecked, true)
        }
    }

    func testKnownTideIsNotCapped() async throws {
        // A big tide with a good window, and one too small to matter.
        for range in [2.5, 0.1] {
            let rec = try await recommender(tide: "high") { range * cos((Double($0) - 2) * 2 * .pi / 12.42) }
                .search(request, profile: rider, today: "2026-10-06").recommendations[0]
            XCTAssertFalse(rec.tideUnchecked)
            XCTAssertNil(rec.scoreBeforeTide)
            XCTAssertEqual(rec.kiteVerdict, .go)
        }
    }

    /// A forecast saved without its tide is asked again after 10 minutes, not 2 hours.
    func testMissingTideIsAskedAgainSoon() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let s = spot(tide: "high"), day = "2026-10-06"
        func cache(_ level: @escaping @Sendable (Int) -> Double?) -> CachedForecastProvider {
            var c = CachedForecastProvider(upstream: TideForecast(level: level), directory: dir)
            c.prefetchDays = 1
            return c
        }
        _ = try await cache { _ in nil }.forecasts(for: [s], day: day)
        let soon = try await cache { Double($0) / 10 }.forecasts(for: [s], day: day)["s"]
        XCTAssertEqual(soon?.isMissingTide, true, "still the saved copy")
        var later = cache { Double($0) / 10 }
        later.missingTideTTL = 0
        let refetched = try await later.forecasts(for: [s], day: day)["s"]
        XCTAssertEqual(refetched?.isMissingTide, false)
        // With its tide, the copy lasts the full 2 h.
        var again = cache { _ in nil }
        again.missingTideTTL = 0
        let kept = try await again.forecasts(for: [s], day: day)["s"]
        XCTAssertEqual(kept?.isMissingTide, false)
    }
}
