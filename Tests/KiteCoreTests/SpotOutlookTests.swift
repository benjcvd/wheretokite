import XCTest
@testable import KiteCore

/// WHE-310: the spot page's 4-day strip grades each day as that day's search would.
final class SpotOutlookTests: XCTestCase {
    typealias DayWind = NextWindowTests.DayWind
    typealias Models = NextWindowTests.Models

    /// Counts forecast requests and the days asked.
    final class Counting: ForecastProvider, @unchecked Sendable {
        let inner: ForecastProvider
        var calls: [[String]] = []
        init(_ inner: ForecastProvider) { self.inner = inner }
        func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
            try await inner.forecasts(for: spots, day: day)
        }
        func forecasts(for spots: [Spot], days: [String]) async throws -> [String: [String: DayForecast]] {
            calls.append(days)
            var out: [String: [String: DayForecast]] = [:]
            for d in days { out[d] = try await inner.forecasts(for: spots, day: d) }
            return out
        }
    }

    let spot = Spot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 165)
    let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
    var req: SearchRequest {
        SearchRequest(origin: Coordinate(latitude: 45, longitude: 0), maxDriveMinutes: 60, day: "2026-11-06",
                      slot: .fullDay, intensity: nil, distanceMatters: false)
    }
    let days = ["2026-11-06", "2026-11-07", "2026-11-08", "2026-11-09"]

    func testEachDayMatchesThatDaysSearch() async throws {
        // 7th: the main forecast says 18 kn but the models see 4 → capped like in the search.
        let wind = ["2026-11-06": 4.0, "2026-11-07": 18, "2026-11-08": 18, "2026-11-09": 2]
        let counting = Counting(DayWind(kn: wind))
        let r = Recommender(spots: [spot], forecast: counting, driveTime: StraightLineDriveTime(),
                            confidence: Models(kn: ["2026-11-06": 4, "2026-11-07": 4, "2026-11-08": 18, "2026-11-09": 2]))
        let searched = try await r.search(req, profile: rider, today: "2026-11-06").recommendations[0]
        counting.calls = []

        let strip = await r.outlook(for: searched, request: req, days: days, profile: rider, today: "2026-11-06")
        XCTAssertEqual(strip.map(\.day), days)
        // One forecast read for the 3 other days; the searched day is the search's own answer.
        XCTAssertEqual(counting.calls, [Array(days.dropFirst())])
        XCTAssertEqual(strip[0].recommendation?.finalScore, searched.finalScore)

        for d in days.dropFirst() {
            var r2 = req; r2.day = d
            let full = try await r.search(r2, profile: rider, today: "2026-11-06").recommendations[0]
            let shown = try XCTUnwrap(strip.first { $0.day == d }?.recommendation)
            XCTAssertEqual(shown.finalScore, full.finalScore, d)
            XCTAssertEqual(shown.kiteVerdict, full.kiteVerdict, d)
        }
        // The models' doubt holds the 7th back; the 8th is kiteable.
        let seventh = try XCTUnwrap(strip[1].recommendation)
        let eighth = try XCTUnwrap(strip[2].recommendation)
        XCTAssertLessThan(seventh.finalScore, eighth.finalScore)
        XCTAssertNotNil(seventh.scoreBeforeChance)
    }

    func testMissingForecastLeavesAGap() async throws {
        struct Empty: ForecastProvider {
            func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] { [:] }
        }
        let r = Recommender(spots: [spot], forecast: Empty(), driveTime: StraightLineDriveTime(), confidence: nil)
        let searched = SpotRecommendation(spot: spot, driveMinutes: 20, driveIsEstimate: false, windScore: 70,
                                          finalScore: 70, window: (12, 15), hours: [], reason: "")
        let strip = await r.outlook(for: searched, request: req, days: days, profile: rider, today: "2026-11-06")
        XCTAssertEqual(strip.count, 4)
        XCTAssertEqual(strip[0].recommendation?.finalScore, 70)
        XCTAssertTrue(strip.dropFirst().allSatisfy { $0.recommendation == nil })
    }

    func testStormDayScoresZero() async throws {
        struct Stormy: ForecastProvider {
            func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
                Dictionary(uniqueKeysWithValues: spots.map { spot in
                    (spot.id, DayForecast(day: day, hours: (9...17).map {
                        var w = HourlyWind(localTime: String(format: "\(day)T%02d:00", $0), speedKn: 18, gustKn: 21,
                                           directionDeg: 210)
                        if day == "2026-11-07" { w.weatherCode = 95 }
                        return w
                    }))
                })
            }
        }
        let r = Recommender(spots: [spot], forecast: Stormy(), driveTime: StraightLineDriveTime(), confidence: nil)
        let searched = try await r.search(req, profile: rider, today: "2026-11-06").recommendations[0]
        let strip = await r.outlook(for: searched, request: req, days: days, profile: rider, today: "2026-11-06")
        XCTAssertEqual(strip[1].recommendation?.finalScore, 0)
        XCTAssertGreaterThan(strip[2].recommendation?.finalScore ?? 0, 0)
    }
}
