import KiteCore
import XCTest
@testable import WhereToKite

/// WHE-557: what the Go alert says.
@MainActor
final class GoAlertsTests: XCTestCase {
    private func summary(kite: Double?, min: Int = 17, max: Int = 21) -> GoAlert.Summary {
        GoAlert.Summary(spotId: "es-castelldefels", spotName: "Castelldefels", day: "2026-07-02",
                        windowStart: 14, windowEnd: 16, minKn: min, maxKn: max, kiteSize: kite, driveMinutes: 45)
    }

    func testNamesSpotDayWindKiteAndDrive() {
        let tomorrow = GoAlerts.content(summary(kite: 9), today: false)
        XCTAssertEqual(tomorrow.title, "Go tomorrow at Castelldefels")
        XCTAssertEqual(tomorrow.body, "17–21 kn from 14:00 to 16:00 on your 9 m, 45 min away.")
        XCTAssertEqual(GoAlerts.content(summary(kite: 10.5), today: true).title, "Go today at Castelldefels")
        XCTAssertTrue(GoAlerts.content(summary(kite: 10.5), today: true).body.contains("10.5 m"))
    }

    func testOneWindNumberAndNoKite() {
        XCTAssertEqual(GoAlerts.content(summary(kite: nil, min: 18, max: 18), today: false).body,
                       "18 kn from 14:00 to 16:00, 45 min away.")
    }
}
