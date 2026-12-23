import XCTest
@testable import WhereToKite

/// Free vs Pro limits (Plan.swift).
final class PlanTests: XCTestCase {
    /// 16 Nov 2026 (Ben): every active catalogue spot is free, secondary ("pro" tier) ones too.
    func testFreePlanSeesEverySpot() {
        XCTAssertTrue(Entitlements.free.proSpots)
        XCTAssertTrue(Entitlements.pro.proSpots)
    }

    /// The other free limits are unchanged by that decision.
    func testFreeLimitsUnchanged() {
        XCTAssertEqual(Entitlements.free.maxResults, 5)
        XCTAssertEqual(Entitlements.free.maxDriveMinutes, 180)
        XCTAssertEqual(Entitlements.free.forecastDays, 4)
        XCTAssertTrue(Entitlements.free.nextWindow, "WHE-311: free riders see the next good day")
    }

    /// WHE-272: with Pro hidden (v1) free riders see every kiteable spot; the top-5 cap
    /// only applies once Pro is visible, alongside its "+N more" line.
    func testResultCapOnlyWhenProVisible() {
        XCTAssertNil(PlanStore.resultCap(.free, showsPro: false))
        XCTAssertEqual(PlanStore.resultCap(.free, showsPro: true), 5)
        XCTAssertNil(PlanStore.resultCap(.pro, showsPro: true))
    }

    @MainActor func testShippedModeShowsEveryKiteableSpot() {
        if PlanStore.mode == .freeOnly { XCTAssertNil(PlanStore().resultCap) }
    }
}
