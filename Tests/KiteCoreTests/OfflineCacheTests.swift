import XCTest
@testable import KiteCore

/// Offline on the beach: the last forecasts stay usable, marked with their age (WHE-147).
final class OfflineCacheTests: XCTestCase {
    let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
    let day = DayString.from(Date())

    func spot(_ id: String) -> Spot {
        Spot(id: id, name: id, latitude: 45, longitude: 0.05 + Double(id.count) * 0.01, seaFacingDeg: 165)
    }

    /// Answers with a steady breeze, or fails every call with `error` (some spots only, if set).
    final class Upstream: ForecastProvider, @unchecked Sendable {
        private let lock = NSLock()
        private var _error: Error?
        private var _failing: Set<String>?
        func fail(_ error: Error?, only ids: Set<String>? = nil) { lock.withLock { _error = error; _failing = ids } }

        func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
            try await forecasts(for: spots, days: [day], waves: false)[day] ?? [:]
        }
        func forecasts(for spots: [Spot], days: [String], waves: Bool) async throws -> [String: [String: DayForecast]] {
            let (error, failing) = lock.withLock { (_error, _failing) }
            if let error, failing == nil { throw error }
            var out: [String: [String: DayForecast]] = [:]
            for day in days {
                for s in spots where !(failing?.contains(s.id) ?? false) {
                    let hours = (0..<24).map { h in
                        HourlyWind(localTime: day + String(format: "T%02d:00", h), speedKn: 18, gustKn: 22,
                                   directionDeg: 165)
                    }
                    out[day, default: [:]][s.id] = DayForecast(day: day, hours: hours, utcOffsetSeconds: 3600)
                }
            }
            return out
        }
    }

    func cache(_ upstream: Upstream, dir: URL) -> CachedForecastProvider {
        var c = CachedForecastProvider(upstream: upstream, directory: dir)
        c.prefetchDays = 1
        return c
    }

    func tempDir() -> URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        addTeardownBlock { try? FileManager.default.removeItem(at: dir) }
        return dir
    }

    func testOfflineServesTheLastCopyWithItsAge() async throws {
        let upstream = Upstream(), dir = tempDir()
        let before = Date()
        _ = try await cache(upstream, dir: dir).forecasts(for: [spot("a")], days: [day], waves: false)
        upstream.fail(URLError(.notConnectedToInternet))
        var expired = cache(upstream, dir: dir)
        expired.ttl = 0   // the copy is past its 2 h: normally refetched
        let got = try await expired.forecasts(for: [spot("a")], days: [day], waves: false)
        let f = try XCTUnwrap(got[day]?["a"])
        let since = try XCTUnwrap(f.staleSince)
        XCTAssertGreaterThanOrEqual(since.timeIntervalSince(before), -1)
        XCTAssertEqual(f.hours.count, 24)
    }

    func testAFreshCopyIsNotMarkedStale() async throws {
        let upstream = Upstream(), dir = tempDir()
        _ = try await cache(upstream, dir: dir).forecasts(for: [spot("a")], days: [day], waves: false)
        upstream.fail(URLError(.notConnectedToInternet))
        let f = try await cache(upstream, dir: dir).forecasts(for: [spot("a")], days: [day], waves: false)[day]?["a"]
        XCTAssertNotNil(f)
        XCTAssertNil(f?.staleSince)
    }

    func testTooOldOrNothingCachedStillFails() async throws {
        let upstream = Upstream(), dir = tempDir()
        _ = try await cache(upstream, dir: dir).forecasts(for: [spot("a")], days: [day], waves: false)
        upstream.fail(URLError(.notConnectedToInternet))
        var old = cache(upstream, dir: dir)
        old.ttl = 0
        old.offlineMaxAge = 0
        do {
            _ = try await old.forecasts(for: [spot("a")], days: [day], waves: false)
            XCTFail("a copy older than offlineMaxAge must not be served")
        } catch {}
        do {
            _ = try await cache(upstream, dir: tempDir()).forecasts(for: [spot("a")], days: [day], waves: false)
            XCTFail("nothing cached: the failure stands")
        } catch {}
    }

    func testACancelledSearchDoesNotServeOldCopies() async throws {
        let upstream = Upstream(), dir = tempDir()
        _ = try await cache(upstream, dir: dir).forecasts(for: [spot("a")], days: [day], waves: false)
        upstream.fail(URLError(.cancelled))
        var expired = cache(upstream, dir: dir)
        expired.ttl = 0
        do {
            _ = try await expired.forecasts(for: [spot("a")], days: [day], waves: false)
            XCTFail("cancelled is not offline")
        } catch {}
    }

    func testSpotsInAFailedBatchFallBackToTheirOldCopy() async throws {
        let upstream = Upstream(), dir = tempDir()
        _ = try await cache(upstream, dir: dir).forecasts(for: [spot("a"), spot("bb")], days: [day], waves: false)
        upstream.fail(ForecastError.badResponse("busy"), only: ["bb"])
        var expired = cache(upstream, dir: dir)
        expired.ttl = 0
        let got = try await expired.forecasts(for: [spot("a"), spot("bb")], days: [day], waves: false)[day] ?? [:]
        XCTAssertNil(got["a"]?.staleSince, "fetched again")
        XCTAssertNotNil(got["bb"]?.staleSince, "old copy")
    }

    func testSearchReportsTheForecastAge() async throws {
        let upstream = Upstream(), dir = tempDir()
        let request = SearchRequest(origin: Coordinate(latitude: 45, longitude: 0), maxDriveMinutes: 60,
                                    day: day, slot: .fullDay, intensity: nil, distanceMatters: false)
        var rec = Recommender(spots: [spot("a")], forecast: cache(upstream, dir: dir),
                              driveTime: StraightLineDriveTime(), confidence: nil)
        let online = try await rec.search(request, profile: rider, today: day)
        XCTAssertNil(online.stats.staleSince)
        upstream.fail(URLError(.timedOut))
        var expired = cache(upstream, dir: dir)
        expired.ttl = 0
        rec.forecast = expired
        let offline = try await rec.search(request, profile: rider, today: day)
        XCTAssertNotNil(offline.stats.staleSince)
        XCTAssertEqual(offline.recommendations.count, 1)
        XCTAssertEqual(offline.stats.forecastMissing, 0)
    }

    /// Ben: past 3 h offline the forecast isn't reliable, the search fails.
    func testOldCopiesServeForThreeHoursAtMost() {
        let c = CachedForecastProvider(upstream: Upstream(), directory: tempDir())
        XCTAssertEqual(c.offlineMaxAge, 3 * 3600)
    }
}
