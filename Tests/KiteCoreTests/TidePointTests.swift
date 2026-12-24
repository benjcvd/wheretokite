import XCTest
@testable import KiteCore

/// A spot the marine model has no water for reads its tide at a point at sea, later (WHE-582).
final class TidePointTests: XCTestCase {
    func spot(_ id: String, point: TidePoint?) -> Spot {
        var s = Spot(id: id, name: id, latitude: point == nil ? 50 : 38.749, longitude: -8.971, seaFacingDeg: 320)
        s.waterType = "lagoon"
        s.tide = "not-low"
        s.tidePoint = point
        return s
    }

    let point = TidePoint(latitude: 38.70, longitude: -9.21, delayMinutes: 60)

    func provider() -> OpenMeteoProvider {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [TidePointStub.self]
        var p = OpenMeteoProvider(model: "best_match")
        p.cellByModel = [:]
        p.session = URLSession(configuration: config)
        return p
    }

    func testDecodesFromTheCatalogue() throws {
        let json = """
        {"id": "pt-alcochete", "name": "Alcochete", "latitude": 38.74894, "longitude": -8.97141, "tide": "not-low",
         "tidePoint": {"latitude": 38.7, "longitude": -9.21, "delayMinutes": 60}}
        """
        XCTAssertEqual(try JSONDecoder().decode(Spot.self, from: Data(json.utf8)).tidePoint, point)
    }

    func testDelayMovesLevelsLater() {
        let sea = ["2026-10-05T23:00": 1.0, "2026-10-06T00:00": 2.0, "2026-10-06T01:00": 4.0]
        XCTAssertEqual(OpenMeteoProvider.delayed(sea, minutes: 60), ["2026-10-06T00:00": 1, "2026-10-06T01:00": 2])
        XCTAssertEqual(OpenMeteoProvider.delayed(sea, minutes: 30), ["2026-10-06T00:00": 1.5, "2026-10-06T01:00": 3])
        XCTAssertEqual(OpenMeteoProvider.delayed(sea, minutes: 0), sea)
    }

    func testAGapInTheSourceStaysAGap() {
        let sea = ["2026-10-06T00:00": 2.0, "2026-10-06T02:00": 4.0, "2026-10-06T03:00": 5.0]
        XCTAssertEqual(OpenMeteoProvider.delayed(sea, minutes: 60), ["2026-10-06T03:00": 4])
    }

    /// The whole day has a tide, midnight included, and spots with their own tide are untouched.
    func testReadsThePointAndCoversTheWholeDay() async {
        let own = spot("own", point: nil), estuary = spot("estuary", point: point)
        let tides = await provider().fetchTides([own, estuary], from: "2026-10-06", to: "2026-10-06")
        XCTAssertEqual(tides["own"]?["2026-10-06T05:00"], 5)
        XCTAssertEqual(tides["own"]?.count, 24)
        XCTAssertEqual(tides["estuary"]?["2026-10-06T05:00"], 4)
        XCTAssertEqual(tides["estuary"]?["2026-10-06T00:00"], 23, "from the evening before")
        XCTAssertEqual(tides["estuary"]?.keys.filter { $0.hasPrefix("2026-10-06") }.count, 24)
    }

    /// A spot that just got a tide point doesn't reuse the copy cached without one.
    func testCacheKeepsTidePointsApart() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let recorder = WavesOnDemandTests.Recorder()
        let cache = CachedForecastProvider(upstream: recorder, directory: dir)
        var s = spot("estuary", point: point)
        _ = try await cache.forecasts(for: [s], days: ["2099-10-06"], waves: false)
        let first = recorder.calls.count
        s.tidePoint?.delayMinutes = 30
        _ = try await cache.forecasts(for: [s], days: ["2099-10-06"], waves: false)
        XCTAssertGreaterThan(recorder.calls.count, first)
    }

    /// One failing request leaves only its own spots without a tide.
    func testOneRequestFailingKeepsTheOther() async {
        let own = spot("own", point: nil)
        let bad = spot("bad", point: TidePoint(latitude: 1, longitude: 1, delayMinutes: 60))
        let tides = await provider().fetchTides([own, bad], from: "2026-10-06", to: "2026-10-06")
        XCTAssertEqual(tides["own"]?.count, 24)
        XCTAssertNil(tides["bad"])
    }
}

/// Marine answers whose level is the hour of the day; latitude 1 fails.
final class TidePointStub: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let items = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?.queryItems ?? []
        func value(_ name: String) -> String { items.first { $0.name == name }?.value ?? "" }
        let fails = value("latitude").hasPrefix("1.0")
        var days = [value("start_date")]
        if days[0] != value("end_date") { days.append(value("end_date")) }
        let times = days.flatMap { d in (0..<24).map { String(format: "\"%@T%02d:00\"", d, $0) } }
        let levels = days.flatMap { _ in (0..<24).map(String.init) }
        let body = "{\"hourly\": {\"time\": [\(times.joined(separator: ","))], \"sea_level_height_msl\": [\(levels.joined(separator: ","))]}}"
        let response = HTTPURLResponse(url: request.url!, statusCode: fails ? 500 : 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
