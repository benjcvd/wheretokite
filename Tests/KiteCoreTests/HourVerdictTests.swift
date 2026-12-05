import XCTest
@testable import KiteCore

/// The hour table's dots read each hour's score on the spot grade's thresholds (WHE-312).
final class HourVerdictTests: XCTestCase {
    private func hour(_ score: Double, flags: [String] = []) -> HourScore {
        HourScore(wind: HourlyWind(localTime: "2026-12-05T14:00", speedKn: 18, gustKn: 22, directionDeg: 180),
                  score: score, kite: nil, relativeAngle: 0, flags: flags)
    }

    func testHourVerdictUsesTheSpotGradeThresholds() {
        let b = ScoringRules().verdictFromGrade
        XCTAssertEqual(hour(Double(b.go) / 100).verdict(), .go)
        XCTAssertEqual(hour(Double(b.go - 1) / 100).verdict(), .worthATry)
        XCTAssertEqual(hour(Double(b.worthATry) / 100).verdict(), .worthATry)
        XCTAssertEqual(hour(Double(b.longShot) / 100).verdict(), .longShot)
        XCTAssertEqual(hour(Double(b.longShot - 1) / 100).verdict(), .noGo)
        XCTAssertEqual(hour(0.695).grade, 70)  // rounded like a spot's grade
    }

    func testSafetyHoursAreNoGo() {
        // The engine zeroes unsafe hours; the dot follows the score, never a rule of its own.
        XCTAssertEqual(hour(0, flags: ["thunderstorm risk"]).verdict(), .noGo)
        XCTAssertEqual(hour(0, flags: ["dark"]).verdict(), .noGo)
    }

    func testGradeIsClamped() {
        XCTAssertEqual(hour(1.2).grade, 100)
        XCTAssertEqual(hour(-0.1).grade, 0)
    }
}
