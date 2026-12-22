import XCTest
@testable import KiteCore

/// WHE-557: "a spot within your drive turns Go" alerts.
final class GoAlertTests: XCTestCase {
    private let paris: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Paris")!
        return c
    }()

    private func date(_ day: Int, _ hour: Int) -> Date {
        paris.date(from: DateComponents(year: 2026, month: 7, day: day, hour: hour))!
    }

    private func rec(_ id: String, grade: Int, window: (Int, Int)? = (14, 16), unchecked: Bool = false,
                     kites: [Double?] = [9, 9]) -> SpotRecommendation {
        let hours = kites.enumerated().map { i, k in
            HourScore(wind: HourlyWind(localTime: String(format: "2026-07-02T%02d:00", 14 + i),
                                       speedKn: 17.4 + Double(i) * 3, gustKn: 24, directionDeg: 170),
                      score: 0.9, kite: k.map { KiteRange.make(size: $0, weightKg: 75) },
                      relativeAngle: 60, flags: [])
        }
        var r = SpotRecommendation(spot: Spot(id: id, name: id.capitalized, latitude: 41, longitude: 2, seaFacingDeg: 165),
                                   driveMinutes: 44.6, driveIsEstimate: false, windScore: grade, finalScore: grade,
                                   window: window, hours: hours, reason: "")
        r.chanceUnchecked = unchecked
        return r
    }

    func testTodayOnlyBeforeTheSessionStarts() {
        XCTAssertEqual(GoAlert.days(now: date(1, 7), sessionStartHour: 13, calendar: paris), ["2026-07-01", "2026-07-02"])
        XCTAssertEqual(GoAlert.days(now: date(1, 13), sessionStartHour: 13, calendar: paris), ["2026-07-02"])
        XCTAssertEqual(GoAlert.days(now: date(1, 19), sessionStartHour: 9, calendar: paris), ["2026-07-02"])
    }

    func testPicksTheBestRankedGoOnly() {
        XCTAssertNil(GoAlert.pick([rec("a", grade: 65), rec("b", grade: 40)]), "Worth a try is not an alert")
        XCTAssertEqual(GoAlert.pick([rec("a", grade: 65), rec("b", grade: 80), rec("c", grade: 90)])?.spot.id, "b")
    }

    func testNoGoWithoutTheModelsCheckedOrAWindow() {
        XCTAssertNil(GoAlert.pick([rec("a", grade: 80, unchecked: true)]))
        XCTAssertNil(GoAlert.pick([rec("a", grade: 80, window: nil)]))
    }

    func testSummaryNamesWindowWindKiteAndDrive() {
        let s = GoAlert.summary(rec("castelldefels", grade: 80, kites: [9, 12]), day: "2026-07-02")
        XCTAssertEqual(s?.windowStart, 14)
        XCTAssertEqual(s?.windowEnd, 16)
        XCTAssertEqual(s?.minKn, 17)
        XCTAssertEqual(s?.maxKn, 20)
        XCTAssertEqual(s?.kiteSize, 9, "a tie goes to the smaller kite")
        XCTAssertEqual(s?.driveMinutes, 45)
        XCTAssertNil(GoAlert.summary(rec("a", grade: 80, kites: [nil, nil]), day: "2026-07-02")?.kiteSize)
    }

    func testOneAlertPerDayAndOldDaysForgotten() {
        var ledger = GoAlert.Ledger()
        XCTAssertTrue(ledger.shouldSend(day: "2026-07-02"))
        ledger.record(day: "2026-07-02", spotId: "a", today: "2026-07-01")
        XCTAssertFalse(ledger.shouldSend(day: "2026-07-02"))
        XCTAssertTrue(ledger.shouldSend(day: "2026-07-03"))
        ledger.record(day: "2026-07-03", spotId: "b", today: "2026-07-03")
        XCTAssertEqual(ledger.sent, ["2026-07-03": "b"])
    }
}
