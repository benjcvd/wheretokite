import XCTest

/// Throwaway reviewer walkthrough (WHE-567): tabs, and the no-wind home. Not for main.
final class ReviewTabsTests: XCTestCase {
    @MainActor
    func testTabs() throws {
        let env = ProcessInfo.processInfo.environment
        let dir = env["SHOTS_DIR"] ?? "/tmp", tag = env["REVIEW_TAG"] ?? "tabs"
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-resetUserSpots", "-searchOrigin", env["REVIEW_ORIGIN"] ?? "41.3874,2.1686",
                               "-AppleLanguages", "(en)", "-AppleLocale", "en_GB"]
        var n = 0
        func shot(_ name: String) {
            n += 1
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(dir)/\(tag)-\(n)-\(name).png"))
        }
        app.launch()
        let box = app.descendants(matching: .any)["acceptTerms"].firstMatch
        XCTAssertTrue(box.waitForExistence(timeout: 8))
        for _ in 0..<6 where !box.isHittable { app.swipeUp() }
        box.tap()
        app.buttons["Start"].firstMatch.tap()
        let tomorrow = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Tomorrow'")).firstMatch
        XCTAssertTrue(tomorrow.waitForExistence(timeout: 10))
        tomorrow.tap()
        sleep(22)
        shot("tomorrow")
        for (i, name) in ["", "favorites", "myspots", "me"].enumerated() where i > 0 {
            app.tabBars.buttons.element(boundBy: i).tap(); sleep(2); shot(name)
            if i == 3 { for s in 1...4 { app.swipeUp(); sleep(1); shot("me-scroll\(s)") } }
        }
    }
}
