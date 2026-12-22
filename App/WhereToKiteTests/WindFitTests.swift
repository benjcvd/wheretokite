import XCTest
import KiteCore
@testable import WhereToKite

/// The spot page colours each hour by what its wind means, not by a grade (WHE-152).
final class WindFitTests: XCTestCase {
    private func hour(score: Double, flags: [String]) -> HourScore {
        let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
        var h = scorer.score(HourlyWind(localTime: "2026-08-24T15:00", speedKn: 15, gustKn: 20, directionDeg: 90),
                             relativeAngle: 30)
        h.score = score
        h.flags = flags
        return h
    }

    func testRideableAndWindLimits() {
        XCTAssertEqual(hour(score: 0.4, flags: ["gusty"]).windFit, .rideable)
        XCTAssertEqual(hour(score: 0, flags: ["too light"]).windFit, .tooLight)
        XCTAssertEqual(hour(score: 0, flags: ["too strong for level"]).windFit, .tooStrong)
        XCTAssertEqual(hour(score: 0, flags: ["too strong for quiver"]).windFit, .tooStrong)
        XCTAssertEqual(hour(score: 0, flags: ["tide too low"]).windFit, .noGo)
    }

    func testSafetyWinsOverWindStrength() {
        XCTAssertEqual(hour(score: 0, flags: ["thunderstorm risk", "too light"]).windFit, .noGo)
        XCTAssertEqual(hour(score: 0, flags: ["dark", "too strong for quiver"]).windFit, .noGo)
        XCTAssertEqual(hour(score: 0, flags: ["kiting banned"]).windFit, .noGo)
        XCTAssertEqual(hour(score: 0, flags: ["offshore component"]).windFit, .noGo)
    }
}

/// The top card shows the gusts like every other row (WHE-277).
final class TopCardWindTests: XCTestCase {
    private func rec(_ winds: [(hour: Int, speed: Double, gust: Double)], window: (Int, Int)?) throws -> SpotRecommendation {
        let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
        let hours = winds.map { w in
            scorer.score(HourlyWind(localTime: "2026-08-24T\(w.hour):00", speedKn: w.speed, gustKn: w.gust, directionDeg: 90),
                         relativeAngle: 30)
        }
        let spot = try JSONDecoder().decode(Spot.self, from: Data(#"{"id":"x","name":"X","latitude":0,"longitude":0}"#.utf8))
        return SpotRecommendation(spot: spot, driveMinutes: 60, driveIsEstimate: false, windScore: 80, finalScore: 80,
                                  window: window, hours: hours, reason: "")
    }

    func testRangeThenStrongestGustInTheWindow() throws {
        let r = try rec([(13, 25, 35), (14, 13.2, 17), (15, 17.6, 24.6), (16, 30, 40)], window: (14, 16))
        XCTAssertEqual(r.windRangeWithGusts, "13–18 kn · gusts 25")
    }

    func testNoWindowNoText() throws {
        XCTAssertNil(try rec([(14, 15, 20)], window: nil).windRangeWithGusts)
    }

    /// WHE-309: orange only past the kite's top wind plus the level's margin (Ben: a 20 kn kite
    /// takes gusts to 23–24), the engine's "overpowered in gusts" rule.
    func testGustsAboveTheKitePlusMargin() throws {
        let calm = try rec([(14, 15, 18), (15, 16, 19)], window: (14, 16))
        let kite = try XCTUnwrap(calm.suggestedKite)
        let margin = ScoringRules().gustOverpowerMarginKn(.intermediate, intensity: nil)
        XCTAssertFalse(calm.gustsAboveKite)
        let justOver = try rec([(14, 15, 18), (15, 16, kite.maxKn + 1)], window: (14, 16))
        XCTAssertFalse(justOver.gustsAboveKite, "1 kn over the kite's top is within the margin")
        let gusty = try rec([(14, 15, 18), (15, 16, kite.maxKn + margin + 1)], window: (14, 16))
        XCTAssertTrue(gusty.gustsAboveKite)
        XCTAssertEqual(gusty.windowGustKn, Int((kite.maxKn + margin + 1).rounded()))
        XCTAssertEqual(gusty.windRangeAndDirection, "15–16 kn · \(gusty.windDirectionLabel!)")
        XCTAssertFalse(try rec([(14, 15, 40)], window: nil).gustsAboveKite, "no window, no tag")
    }
}

/// The spot page drops the verdict banner when it only repeats the hero (WHE-283).
@MainActor
final class VerdictBannerTests: XCTestCase {
    private func rec(score: Int) throws -> SpotRecommendation {
        let spot = try JSONDecoder().decode(Spot.self, from: Data(#"{"id":"x","name":"X","latitude":0,"longitude":0}"#.utf8))
        return SpotRecommendation(spot: spot, driveMinutes: 60, driveIsEstimate: false, windScore: score, finalScore: score,
                                  window: (14, 16), hours: [], reason: "")
    }

    func testGoBannerHiddenOthersShown() throws {
        let b = ScoringRules().verdictFromGrade
        XCTAssertTrue(VerdictBanner.repeatsHero(try rec(score: b.go)))
        XCTAssertFalse(VerdictBanner.repeatsHero(try rec(score: b.go - 1)))
        XCTAssertFalse(VerdictBanner.repeatsHero(try rec(score: 0)))
    }
}

/// VoiceOver's audio graph of the wind chart (WHE-149).
final class WindChartDescriptorTests: XCTestCase {
    private func hours(_ winds: [(Int, Double, Double)]) -> [HourScore] {
        let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
        return winds.map { w in
            scorer.score(HourlyWind(localTime: "2026-08-24T\(w.0):00", speedKn: w.1, gustKn: w.2, directionDeg: 90),
                         relativeAngle: 30)
        }
    }

    func testSummaryGivesRangePeakAndRideableHours() throws {
        let hs = hours([(13, 9, 12), (14, 16, 21), (15, 18.4, 24), (16, 14, 18)])
        let kite = try XCTUnwrap(Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
            .kiteRanges.first { $0.size == 12 })
        let d = WindChartDescriptor(spotName: "X", hours: hs, kite: kite, yMax: 30)
        XCTAssertTrue(d.summary.hasPrefix("Wind 9 to 18 knots from 13h to 16h, strongest at 15h with gusts 24."), d.summary)
        let rideable = hs.filter { $0.windFit(for: kite) == .rideable }
        XCTAssertFalse(rideable.isEmpty)
        XCTAssertTrue(d.summary.contains("Rideable with your 12 m:"), d.summary)
    }

    func testTwoSeriesOnePointPerHour() {
        let hs = hours([(13, 9, 12), (14, 16, 21)])
        let chart = WindChartDescriptor(spotName: "X", hours: hs, kite: nil, yMax: 25).makeChartDescriptor()
        XCTAssertEqual(chart.series.map(\.dataPoints.count), [2, 2])
        XCTAssertEqual(chart.series.map(\.name), ["Wind", "Gusts"])
    }

    func testEmptySlotHasNoSummary() {
        XCTAssertEqual(WindChartDescriptor(spotName: "X", hours: [], kite: nil, yMax: 25).summary, "")
    }
}
