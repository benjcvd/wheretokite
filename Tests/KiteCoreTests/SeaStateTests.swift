import XCTest
@testable import KiteCore

/// The waves tile on the spot page (WHE-142): read from the forecast the search already has.
final class SeaStateTests: XCTestCase {
    func hour(_ h: Int, waves: Double?) -> HourScore {
        var w = HourlyWind(localTime: String(format: "2026-12-20T%02d:00", h), speedKn: 18, gustKn: 22, directionDeg: 180)
        w.waveHeightM = waves
        return HourScore(wind: w, score: 0.8, kite: nil, relativeAngle: 0, flags: [])
    }

    func rec(_ waves: [Int: Double?], window: (Int, Int)?) -> SpotRecommendation {
        let hours = waves.keys.sorted().map { hour($0, waves: waves[$0]!) }
        return SpotRecommendation(spot: Spot(id: "s", name: "s", latitude: 41, longitude: 2, seaFacingDeg: 180),
                                  driveMinutes: 30, driveIsEstimate: false, windScore: 80, finalScore: 80,
                                  window: window.map { (start: $0.0, end: $0.1) }, hours: hours, reason: "")
    }

    func testStateUsesTheFlatAndWavyLines() {
        let rules = ScoringRules()
        XCTAssertEqual(rules.seaState(waveHeightM: 0.3), .flat)
        XCTAssertEqual(rules.seaState(waveHeightM: 0.5), .flat)
        XCTAssertEqual(rules.seaState(waveHeightM: 0.7), .chop)
        XCTAssertEqual(rules.seaState(waveHeightM: 1.0), .waves)
    }

    func testSummaryCoversOnlyTheWindow() {
        let r = rec([12: 0.4, 13: 0.6, 14: 0.8, 15: 1.6], window: (12, 15))
        XCTAssertEqual(r.waveSummary(), WaveSummary(minM: 0.4, maxM: 0.8, state: .chop))
    }

    func testWaterTemperatureIsTheWindowMean() {
        var r = rec([12: 0.4, 13: 0.4, 15: 0.4], window: (12, 14))
        for (i, t) in [15.0, 16.0, 25.0].enumerated() { r.hours[i].wind.waterTempC = t }
        XCTAssertEqual(r.waveSummary()?.waterTempC, 15.5)
    }

    func testNoWaveDataHidesTheTile() {
        XCTAssertNil(rec([12: nil, 13: nil], window: (12, 14)).waveSummary())
    }

    func testWithoutAWindowUsesTheScoredHours() {
        var r = rec([10: 1.2, 11: 1.4, 16: 0.2], window: nil)
        r.scoredHours = (10, 12)
        XCTAssertEqual(r.waveSummary(), WaveSummary(minM: 1.2, maxM: 1.4, state: .waves))
    }
}
