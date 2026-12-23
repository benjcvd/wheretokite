import XCTest
import KiteCore
@testable import WhereToKite

/// WHE-164: a failed search must not leave the previous answer on screen under new settings.
@MainActor
final class SearchModelTests: XCTestCase {
    /// 18 kn on `goodDay`, fails on any other day (a server hiccup).
    struct FlakyForecast: ForecastProvider {
        struct Down: Error {}
        let goodDay: String
        func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
            guard day == goodDay else { throw Down() }
            return Dictionary(uniqueKeysWithValues: spots.map { spot in
                (spot.id, DayForecast(day: day, hours: (0...23).map {
                    HourlyWind(localTime: String(format: "\(day)T%02d:00", $0), speedKn: 18, gustKn: 20, directionDeg: 210)
                }))
            })
        }
    }

    func testFailedSearchClearsThePreviousResult() async {
        let spot = Spot.userSpot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 165)
        let days = DayOption.next(3).map(\.id)
        let recommender = Recommender(spots: [spot], forecast: FlakyForecast(goodDay: days[1]),
                                      driveTime: StraightLineDriveTime(), confidence: nil)
        let model = SearchModel(recommender: recommender, catalog: [spot])
        let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
        var options = SearchOptions()
        options.start = StartPoint(name: "Here", coordinate: Coordinate(latitude: 45, longitude: 0))
        options.slot = .fullDay
        options.day = days[1]

        await model.run(options, profile: rider, userSpots: [], lookaheadDays: 0)
        XCTAssertEqual(model.result?.request.day, days[1])
        XCTAssertNil(model.error)

        // The rider taps the next day and the forecast fails.
        options.day = days[2]
        await model.run(options, profile: rider, userSpots: [], lookaheadDays: 0)
        XCTAssertNotNil(model.error)
        XCTAssertNil(model.result, "the previous day's answer must not stay under the new day")
        XCTAssertNil(model.finishedAt)
        XCTAssertNil(model.progress)
    }

    /// 18 kn every day; each day answers after its own delay in ms (a slow network).
    struct SlowForecast: ForecastProvider {
        let delays: [String: Int]
        func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
            if let ms = delays[day] { try? await Task.sleep(for: .milliseconds(ms)) }
            return try await FlakyForecast(goodDay: day).forecasts(for: spots, day: day)
        }
    }

    /// WHE-275: a pull-to-refresh on the old day that lands after the rider's newer search
    /// must not put the old day's answer back, nor clear the spinner of a search still running.
    func testOlderRunFinishingLastIsDropped() async {
        let spot = Spot.userSpot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 165)
        let days = DayOption.next(3).map(\.id)
        let recommender = Recommender(spots: [spot], forecast: SlowForecast(delays: [days[1]: 400]),
                                      driveTime: StraightLineDriveTime(), confidence: nil)
        let model = SearchModel(recommender: recommender, catalog: [spot])
        let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
        var options = SearchOptions()
        options.start = StartPoint(name: "Here", coordinate: Coordinate(latitude: 45, longitude: 0))
        options.slot = .fullDay
        options.day = days[1]

        // Pull to refresh on day 1 (slow)…
        let refreshOptions = options
        let refresh = Task { await model.run(refreshOptions, profile: rider, userSpots: [], lookaheadDays: 0) }
        try? await Task.sleep(for: .milliseconds(50))
        // …then the rider taps day 2, which answers first.
        options.day = days[2]
        await model.run(options, profile: rider, userSpots: [], lookaheadDays: 0)
        XCTAssertEqual(model.result?.request.day, days[2])
        let generation = model.generation

        await refresh.value
        XCTAssertEqual(model.result?.request.day, days[2], "the older refresh must not overwrite the newer search")
        XCTAssertEqual(model.generation, generation)
        XCTAssertNil(model.progress)
    }

    /// The stale run must not clear the spinner while the newer search is still running.
    func testOlderRunDoesNotClearTheSpinnerOfANewerOne() async {
        let spot = Spot.userSpot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 165)
        let days = DayOption.next(3).map(\.id)
        let recommender = Recommender(spots: [spot], forecast: SlowForecast(delays: [days[1]: 200, days[2]: 600]),
                                      driveTime: StraightLineDriveTime(), confidence: nil)
        let model = SearchModel(recommender: recommender, catalog: [spot])
        let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
        var options = SearchOptions()
        options.start = StartPoint(name: "Here", coordinate: Coordinate(latitude: 45, longitude: 0))
        options.slot = .fullDay
        options.day = days[1]

        // A refresh on day 1 (200 ms) starts first; the newer search on day 2 takes 600 ms.
        let olderOptions = options
        let older = Task { await model.run(olderOptions, profile: rider, userSpots: [], lookaheadDays: 0) }
        try? await Task.sleep(for: .milliseconds(50))
        options.day = days[2]
        let newerOptions = options
        let newer = Task { await model.run(newerOptions, profile: rider, userSpots: [], lookaheadDays: 0) }
        await older.value
        XCTAssertNotNil(model.progress, "the newer search is still running")
        XCTAssertNil(model.result, "the older answer must not show under the new day")
        await newer.value
        XCTAssertEqual(model.result?.request.day, days[2])
        XCTAssertNil(model.progress)
    }

    /// WHE-282: while a search from a new town runs, the shown result keeps the town it was
    /// searched from, and the "no spot in reach" text names that town.
    func testResultKeepsTheStartItWasSearchedFrom() async {
        let spot = Spot.userSpot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 165)
        let days = DayOption.next(2).map(\.id)
        let recommender = Recommender(spots: [spot], forecast: SlowForecast(delays: [:]),
                                      driveTime: StraightLineDriveTime(), confidence: nil)
        let model = SearchModel(recommender: recommender, catalog: [spot])
        let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
        var options = SearchOptions()
        options.start = StartPoint(name: "Here", coordinate: Coordinate(latitude: 45, longitude: 0))
        options.slot = .fullDay
        options.day = days[1]
        await model.run(options, profile: rider, userSpots: [], lookaheadDays: 0)
        XCTAssertEqual(model.resultStart?.name, "Here")

        // The rider picks another town: until that search finishes, the old answer keeps "Here".
        options.start = StartPoint(name: "Elsewhere", coordinate: Coordinate(latitude: 40, longitude: 0))
        XCTAssertEqual(model.resultStart?.name, "Here")
        let text = ResultsSection.noSpotMessage(start: model.resultStart ?? options.start, maxDriveMinutes: 60)
        XCTAssertTrue(text.contains("Here"))
        XCTAssertFalse(text.contains("Elsewhere"))

        await model.run(options, profile: rider, userSpots: [], lookaheadDays: 0)
        XCTAssertEqual(model.resultStart?.name, "Elsewhere")
    }

    /// WHE-310: the spot page's strip covers the plan's days from today, with the searched day in it,
    /// and a day whose forecast fails shows as a gap instead of hiding the strip.
    func testSpotStripCoversThePlanDays() async {
        let spot = Spot.userSpot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 165)
        let days = DayOption.next(4).map(\.id)
        XCTAssertEqual(SearchModel.stripDays(searched: days[2], count: 4), days)
        let recommender = Recommender(spots: [spot], forecast: FlakyForecast(goodDay: days[1]),
                                      driveTime: StraightLineDriveTime(), confidence: nil)
        let model = SearchModel(recommender: recommender, catalog: [spot])
        let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
        var options = SearchOptions()
        options.start = StartPoint(name: "Here", coordinate: Coordinate(latitude: 45, longitude: 0))
        options.slot = .fullDay
        options.day = days[1]
        await model.run(options, profile: rider, userSpots: [], lookaheadDays: 0)
        guard let rec = model.result?.recommendations.first else { return XCTFail("no result") }

        let strip = await model.outlook(for: rec, days: 4)
        XCTAssertEqual(strip.map(\.day), days)
        XCTAssertEqual(strip[1].recommendation?.finalScore, rec.finalScore, "the searched day keeps its own grade")
        XCTAssertNil(strip[2].recommendation, "a failed forecast is a gap, not a zero")
    }
}
