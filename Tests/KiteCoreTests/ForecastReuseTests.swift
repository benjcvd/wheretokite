import XCTest
@testable import KiteCore

/// Counts requests and fails them all: proves a path needs no network.
final class NoNetwork: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var requests = 0
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.requests += 1
        client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
    }
    override func stopLoading() {}
}

/// WHE-285: one forecast fetch per spot (always today to +6) and the model check computed from it.
final class ForecastReuseTests: XCTestCase {
    let models = ["meteofrance_seamless", "ecmwf_ifs", "gfs_seamless"]
    let cells = ["meteofrance_seamless": "land", "ecmwf_ifs": "sea", "gfs_seamless": "sea"]

    /// Raw series as Open-Meteo returns them for one day: index = local hour.
    func series(day: Int = 0) -> [String: [Double?]] {
        var s: [String: [Double?]] = [:]
        for (k, m) in models.enumerated() {
            s["wind_speed_10m_" + m] = (0..<24).map { h in Double(6 + h % 9 + 2 * k + day) }
            s["wind_direction_10m_" + m] = (0..<24).map { h in Double((180 + 10 * h + 25 * k) % 360) }
            s["wind_gusts_10m_" + m] = (0..<24).map { h in Double(10 + h % 9 + 2 * k) }
        }
        s["wind_speed_10m_gfs_seamless"]?[5] = nil          // a gap in one model
        s["wind_direction_10m_ecmwf_ifs"]?[7] = 999         // an implausible value
        return s
    }

    func forecast(_ day: String, skip: Set<String> = []) -> DayForecast {
        let s = series()
        let hours = (0..<24).compactMap { h in
            Blend.hour(s, index: h, models: models, localTime: day + String(format: "T%02d:00", h), skip: skip)
        }
        var f = DayForecast(day: day, hours: hours, utcOffsetSeconds: 3600)
        f.modelCells = cells
        return f
    }

    func offlineEstimator() -> ConfidenceEstimator {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [NoNetwork.self]
        var e = ConfidenceEstimator()
        e.session = URLSession(configuration: config)
        return e
    }

    func testBlendKeepsEveryModelsOwnWindSkippedOnesToo() throws {
        let w = try XCTUnwrap(Blend.hour(series(), index: 14, models: models, localTime: "2026-12-01T14:00",
                                         skip: ["meteofrance_seamless"]))
        XCTAssertEqual(w.models, ["ecmwf_ifs", "gfs_seamless"])                 // the blend skips it…
        XCTAssertEqual(Set(w.modelReadings?.keys ?? [:].keys), Set(models))     // …the readings keep it
        XCTAssertEqual(w.modelReadings?["ecmwf_ifs"]?.speedKn, 13)
        let gap = try XCTUnwrap(Blend.hour(series(), index: 5, models: models, localTime: "2026-12-01T05:00"))
        XCTAssertNil(gap.modelReadings?["gfs_seamless"])
        let odd = try XCTUnwrap(Blend.hour(series(), index: 7, models: models, localTime: "2026-12-01T07:00"))
        XCTAssertNil(odd.modelReadings?["ecmwf_ifs"])
        // One model: nothing to compare, nothing stored.
        XCTAssertNil(Blend.hour(["wind_speed_10m": [10], "wind_direction_10m": [200]], index: 0,
                                models: ["x"], localTime: "2026-12-01T00:00")?.modelReadings)
    }

    /// The check read from the forecast equals the check computed on the series it would have
    /// fetched (same models, cells, hours), and makes no request, every lead (day 4+: MF dropped).
    func testCheckFromForecastMatchesFetchedSeriesWithoutNetwork() async throws {
        let e = offlineEstimator()
        NoNetwork.requests = 0
        for (today, lead) in [("2026-12-01", 0), ("2026-11-29", 2), ("2026-11-27", 4)] {
            let skip: Set<String> = lead > 3 ? ["meteofrance_seamless"] : []
            let q = [ConfidenceQuery(coordinate: Coordinate(latitude: 41.3, longitude: 2.1), hours: 12...17,
                                     forecast: forecast("2026-12-01", skip: skip)),
                     ConfidenceQuery(coordinate: Coordinate(latitude: 41.4, longitude: 2.2), hours: 10...20,
                                     forecast: forecast("2026-12-01", skip: skip))]
            let out = try await e.estimates(for: q, day: "2026-12-01", today: today)
            for (c, query) in zip(out, q) {
                let ref = ConfidenceEstimator.confidence(hourly: series(), models: e.models(leadDays: lead),
                                                         hours: query.hours, leadDays: lead)
                XCTAssertEqual(c.score, ref.score)
                XCTAssertEqual(c.speedSpreadKn, ref.speedSpreadKn, accuracy: 1e-9)
                XCTAssertEqual(c.directionSpreadDeg ?? -1, ref.directionSpreadDeg ?? -1, accuracy: 1e-9)
                XCTAssertEqual(c.modelsCompared, ref.modelsCompared)
                XCTAssertEqual(c.modelHours, ref.modelHours)
                XCTAssertEqual(c.leadDays, lead)
            }
        }
        XCTAssertEqual(NoNetwork.requests, 0)
    }

    /// Without a usable forecast (none, another day, a model on another cell, old cache) the check
    /// still asks the network, only for those spots.
    func testFallsBackToFetchOnlyWhenTheForecastCantStandIn() async throws {
        let e = offlineEstimator()
        var otherCell = forecast("2026-12-01")
        otherCell.modelCells?["ecmwf_ifs"] = "land"
        var oldCache = forecast("2026-12-01")
        oldCache.modelCells = nil
        XCTAssertNotNil(e.localSeries(forecast("2026-12-01"), day: "2026-12-01", leadDays: 0))
        XCTAssertNil(e.localSeries(forecast("2026-12-02"), day: "2026-12-01", leadDays: 0))
        XCTAssertNil(e.localSeries(otherCell, day: "2026-12-01", leadDays: 0))
        XCTAssertNil(e.localSeries(oldCache, day: "2026-12-01", leadDays: 0))
        // MF on another cell no longer matters once it's past its last day.
        var mfElsewhere = forecast("2026-12-01")
        mfElsewhere.modelCells?["meteofrance_seamless"] = "sea"
        XCTAssertNil(e.localSeries(mfElsewhere, day: "2026-12-01", leadDays: 3))
        XCTAssertNotNil(e.localSeries(mfElsewhere, day: "2026-12-01", leadDays: 4))

        NoNetwork.requests = 0
        let q = [ConfidenceQuery(coordinate: Coordinate(latitude: 41.3, longitude: 2.1), hours: 12...17,
                                 forecast: forecast("2026-12-01")),
                 ConfidenceQuery(coordinate: Coordinate(latitude: 41.4, longitude: 2.2), hours: 12...17)]
        do {
            _ = try await e.estimates(for: q, day: "2026-12-01", today: "2026-12-01")
            XCTFail("the spot without a forecast must be fetched (and fail offline)")
        } catch {}
        XCTAssertGreaterThan(NoNetwork.requests, 0)   // only the spot without a forecast
    }

    func testCacheEntryKeepsTheReadings() throws {
        let f = forecast("2026-12-01")
        let back = try JSONDecoder().decode(DayForecast.self, from: JSONEncoder().encode(f))
        XCTAssertEqual(back, f)
        XCTAssertEqual(back.hours[14].modelReadings?.count, 3)
    }

    func testEverySearchFetchesTheSameWeekFromToday() {
        let cache = CachedForecastProvider(upstream: OpenMeteoProvider(), directory: FileManager.default.temporaryDirectory)
        let week = ["2026-12-01", "2026-12-02", "2026-12-03", "2026-12-04", "2026-12-05", "2026-12-06", "2026-12-07"]
        XCTAssertEqual(cache.window(for: "2026-12-01", today: "2026-12-01"), week)
        XCTAssertEqual(cache.window(for: "2026-12-05", today: "2026-12-01"), week)   // Saturday: same range
        XCTAssertEqual(cache.window(for: "2026-12-09", today: "2026-12-01"), week + ["2026-12-09"])
        XCTAssertEqual(cache.window(for: "2026-11-20", today: "2026-12-01"), ["2026-11-20"])
    }

    /// The provider tags its forecasts with the models and cells they were read on.
    func testProviderTagsModelCells() async throws {
        let one = "{\"utc_offset_seconds\":3600,\"hourly\":{\"time\":[\"2026-12-01T14:00\"],"
        let land = one + "\"wind_speed_10m\":[14],\"wind_direction_10m\":[200],\"wind_gusts_10m\":[18]}}"
        let sea = one + "\"wind_speed_10m_ecmwf_ifs\":[12],\"wind_direction_10m_ecmwf_ifs\":[210],"
            + "\"wind_speed_10m_gfs_seamless\":[16],\"wind_direction_10m_gfs_seamless\":[190]}}"
        CellStub.bodies = ["land": land, "sea": sea]
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CellStub.self]
        var p = OpenMeteoProvider()
        p.session = URLSession(configuration: config)
        p.now = { DayString.date("2026-12-01")! }
        let spot = Spot(id: "s", name: "S", latitude: 41.3, longitude: 2.1, seaFacingDeg: 150)
        let all = try await p.forecasts(for: [spot], day: "2026-12-01")
        let f = try XCTUnwrap(all["s"])
        XCTAssertEqual(f.modelCells, cells)
        XCTAssertEqual(f.hours.first?.modelReadings?["meteofrance_seamless"], ModelReading(speedKn: 14, directionDeg: 200))
        XCTAssertEqual(f.hours.first?.modelReadings?["gfs_seamless"], ModelReading(speedKn: 16, directionDeg: 190))
    }
}

/// Answers by `cell_selection`.
final class CellStub: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var bodies: [String: String] = [:]
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        var data = Data()
        if let stream = request.httpBodyStream {
            stream.open()
            var buf = [UInt8](repeating: 0, count: 4096)
            while stream.hasBytesAvailable { let n = stream.read(&buf, maxLength: buf.count); if n <= 0 { break }; data.append(buf, count: n) }
        }
        let body = String(decoding: data, as: UTF8.self)
        let cell = body.contains("cell_selection=sea") ? "sea" : "land"
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                            cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data((Self.bodies[cell] ?? "").utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
