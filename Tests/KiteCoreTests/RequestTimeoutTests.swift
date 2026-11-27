import XCTest
@testable import KiteCore

/// A hung forecast server gives up after `requestTimeout`, not URLSession's 60 s (WHE-290).
final class RequestTimeoutTests: XCTestCase {
    func session() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [HangingStub.self]
        return URLSession(configuration: config)
    }

    let spot: Spot = {
        var s = Spot(id: "sea", name: "sea", latitude: 45, longitude: 0.05, seaFacingDeg: 165)
        s.waterType = "sea"
        return s
    }()

    func testDefaultIsTwentySeconds() {
        XCTAssertEqual(OpenMeteoProvider().requestTimeout, 20)
        XCTAssertEqual(ConfidenceEstimator().requestTimeout, 20)
    }

    func testForecastAndWaveRequestsCarryTheTimeout() async {
        var p = OpenMeteoProvider(model: "best_match")
        p.cellByModel = [:]
        p.session = session()
        p.requestTimeout = 0.5
        HangingStub.reset()
        let start = Date()
        do {
            _ = try await p.forecasts(for: [spot], days: ["2026-10-06"], waves: true)
            XCTFail("a server that never answers can't return a forecast")
        } catch {}
        XCTAssertLessThan(Date().timeIntervalSince(start), 10, "gave up on the timeout, not after a minute")
        XCTAssertFalse(HangingStub.timeouts.isEmpty)
        XCTAssertTrue(HangingStub.timeouts.allSatisfy { $0 == 0.5 }, "\(HangingStub.timeouts)")
    }

    func testModelCheckCarriesTheTimeout() async {
        var c = ConfidenceEstimator()
        c.session = session()
        c.requestTimeout = 0.5
        HangingStub.reset()
        _ = try? await c.estimates(for: [ConfidenceQuery(coordinate: Coordinate(latitude: 45, longitude: 0.05), hours: 12...14)],
                                   day: "2026-10-06", today: "2026-10-06")
        XCTAssertFalse(HangingStub.timeouts.isEmpty)
        XCTAssertTrue(HangingStub.timeouts.allSatisfy { $0 == 0.5 }, "\(HangingStub.timeouts)")
    }
}

/// Never answers; keeps each request's timeout.
final class HangingStub: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var _timeouts: [TimeInterval] = []
    static let lock = NSLock()
    static var timeouts: [TimeInterval] { lock.withLock { _timeouts } }
    static func reset() { lock.withLock { _timeouts = [] } }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let t = request.timeoutInterval
        Self.lock.withLock { Self._timeouts.append(t) }
    }
    override func stopLoading() {}
}
