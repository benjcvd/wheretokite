import XCTest
@testable import KiteCore

/// Wave height is only downloaded when the rider picked flat or wavy water (WHE-286).
final class WavesOnDemandTests: XCTestCase {
    let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)

    func spot(_ id: String, water: String?) -> Spot {
        var s = Spot(id: id, name: id, latitude: 45, longitude: 0.05, seaFacingDeg: 165)
        s.waterType = water
        return s
    }

    func request(_ water: WaterPreference) -> SearchRequest {
        var r = SearchRequest(origin: Coordinate(latitude: 45, longitude: 0), maxDriveMinutes: 60,
                              day: "2026-10-06", slot: .fullDay, intensity: nil, distanceMatters: false)
        r.water = water
        return r
    }

    /// Records the `waves` flag of every call.
    final class Recorder: ForecastProvider, @unchecked Sendable {
        private let lock = NSLock()
        private var _calls: [Bool] = []
        var calls: [Bool] { lock.withLock { _calls } }
        let inner = WavesForecast(waves: [:])

        func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
            try await inner.forecasts(for: spots, day: day)
        }
        func forecasts(for spots: [Spot], days: [String], waves: Bool) async throws -> [String: [String: DayForecast]] {
            lock.withLock { _calls.append(waves) }
            var out: [String: [String: DayForecast]] = [:]
            for day in days { out[day] = try await inner.forecasts(for: spots, day: day) }
            return out
        }
    }

    func testSearchAsksForWavesOnlyWithAWaterChoice() async throws {
        let recorder = Recorder()
        let rec = Recommender(spots: [spot("sea", water: "sea")], forecast: recorder,
                              driveTime: StraightLineDriveTime(), confidence: nil)
        _ = try await rec.search(request(.either), profile: rider, today: "2026-10-06")
        _ = try await rec.search(request(.flat), profile: rider, today: "2026-10-06")
        _ = try await rec.search(request(.wavy), profile: rider, today: "2026-10-06")
        XCTAssertEqual(recorder.calls, [false, true, true])
    }

    func testNextGoodWindowFollowsTheSameChoice() async {
        let recorder = Recorder()
        let rec = Recommender(spots: [spot("sea", water: "sea")], forecast: recorder,
                              driveTime: StraightLineDriveTime(), confidence: nil)
        _ = await rec.nextGoodWindow(for: request(.either), days: ["2026-10-07"], profile: rider,
                                     minimum: 101, today: "2026-10-06")
        _ = await rec.nextGoodWindow(for: request(.flat), days: ["2026-10-07"], profile: rider,
                                     minimum: 101, today: "2026-10-06")
        XCTAssertEqual(recorder.calls, [false, true])
    }

    // MARK: Cache

    func cache(_ upstream: ForecastProvider) -> CachedForecastProvider {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        addTeardownBlock { try? FileManager.default.removeItem(at: dir) }
        var c = CachedForecastProvider(upstream: upstream, directory: dir)
        c.prefetchDays = 1
        return c
    }

    func testPickingFlatAfterEitherRefetchesSeaSpots() async throws {
        let recorder = Recorder()
        let c = cache(recorder)
        let day = DayString.from(Date())
        _ = try await c.forecasts(for: [spot("sea", water: "sea")], days: [day], waves: false)
        _ = try await c.forecasts(for: [spot("sea", water: "sea")], days: [day], waves: false)
        _ = try await c.forecasts(for: [spot("sea", water: "sea")], days: [day], waves: true)
        XCTAssertEqual(recorder.calls, [false, true], "the wave-less entry can't serve a flat / wavy search")
    }

    func testAnEntryWithWavesServesEither() async throws {
        let recorder = Recorder()
        let c = cache(recorder)
        let day = DayString.from(Date())
        _ = try await c.forecasts(for: [spot("sea", water: "sea")], days: [day], waves: true)
        _ = try await c.forecasts(for: [spot("sea", water: "sea")], days: [day], waves: false)
        XCTAssertEqual(recorder.calls, [true])
    }

    func testLakesNeverRefetchForWaves() async throws {
        let recorder = Recorder()
        let c = cache(recorder)
        let day = DayString.from(Date())
        _ = try await c.forecasts(for: [spot("lake", water: "lake")], days: [day], waves: false)
        _ = try await c.forecasts(for: [spot("lake", water: "lake")], days: [day], waves: true)
        XCTAssertEqual(recorder.calls, [false])
    }

    // MARK: Provider

    func testNoMarineRequestWithoutWaves() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [HostStub.self]
        var p = OpenMeteoProvider(model: "best_match")
        p.cellByModel = [:]
        p.session = URLSession(configuration: config)

        HostStub.reset()
        _ = try await p.forecasts(for: [spot("sea", water: "sea")], days: ["2026-10-06"], waves: false)
        XCTAssertFalse(HostStub.urls.contains { $0.contains("wave_height") }, "\(HostStub.urls)")

        HostStub.reset()
        _ = try await p.forecasts(for: [spot("sea", water: "sea")], days: ["2026-10-06"], waves: true)
        XCTAssertTrue(HostStub.urls.contains { $0.contains("wave_height") }, "\(HostStub.urls)")

        HostStub.reset()
        _ = try await p.forecasts(for: [spot("sea", water: "sea")], days: ["2026-10-06"])
        XCTAssertTrue(HostStub.urls.contains { $0.contains("wave_height") }, "callers without the flag keep waves")
    }
}

/// Answers forecast and marine requests with a minimal body, keeping every URL.
final class HostStub: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var urls: [String] = []
    static let lock = NSLock()
    static func reset() { lock.withLock { urls = [] } }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let url = request.url!.absoluteString
        Self.lock.withLock { Self.urls.append(url) }
        let body = url.contains("marine")
            ? #"{"hourly":{"time":["2026-10-06T13:00"],"wave_height":[0.8]}}"#
            : #"{"hourly":{"time":["2026-10-06T13:00"],"wind_speed_10m":[15],"wind_gusts_10m":[18],"wind_direction_10m":[200]}}"#
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                            cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
