import XCTest

/// App Store screenshots, free plan, from Barcelona on a real forecast (today, or a later day
/// of the free plan's four with TEST_RUNNER_SHOTS_DAY=1…3), so the day shown matches the results:
/// results → spot detail → "How is this scored?" → search options → rider profile → own spot.
/// Run on the 6.9" and 6.3" simulators; see .claude/skills/store-screenshots.
final class StoreScreenshotsTests: XCTestCase {
    @MainActor
    func testStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-searchOrigin", "41.3874,2.1686"]   // no -unlockPro
        app.launch()
        SmokeTests().acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        if let day = ProcessInfo.processInfo.environment["SHOTS_DAY"], day != "0" {
            XCTAssertTrue(app.buttons["day\(day)"].waitForExistence(timeout: 5))
            app.buttons["day\(day)"].tap()
        }

        // Windy spots are often ~2 h away: the free plan's 3 h covers them.
        app.buttons["driveChip"].tap()
        let slider = app.sliders["driveSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 3))
        slider.adjust(toNormalizedSliderPosition: 1)
        sleep(1)
        let options = app.screenshot()
        app.buttons["Done"].tap()

        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        XCTAssertTrue(topSpot.exists || row.exists, "results never loaded")
        sleep(2)
        snapshot(app.screenshot(), "01-results")

        (topSpot.exists ? topSpot : row).tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        sleep(3)  // let the map tiles load
        snapshot(app.screenshot(), "02-spot")
        app.swipeUp()
        sleep(1)
        snapshot(app.screenshot(), "03-spot-hourly")
        app.swipeDown()

        app.buttons["scoreInfo"].tap()
        XCTAssertTrue(app.navigationBars["How is this scored?"].waitForExistence(timeout: 3))
        sleep(1)
        snapshot(app.screenshot(), "04-score")
        app.buttons["Done"].tap()
        sleep(1)
        app.navigationBars.buttons.firstMatch.tap()

        snapshot(options, "05-search")

        app.buttons["riderChip"].tap()
        XCTAssertTrue(app.navigationBars["Rider profile"].waitForExistence(timeout: 3))
        sleep(1)
        snapshot(app.screenshot(), "06-profile")
        app.buttons["Done"].tap()

        // Your own spot: the free plan allows one. Same flow as MySpotsTests.
        app.tabBars.buttons["My spots"].tap()
        let accept = app.buttons["acceptDisclaimer"]
        if accept.waitForExistence(timeout: 2) { accept.tap() }
        let add = app.buttons["Add a spot"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Platja de Castelldefels")
        let result = app.buttons.containing(NSPredicate(format: "label CONTAINS[c] 'Castelldefels'")).firstMatch
        if result.waitForExistence(timeout: 5) { result.tap() } else { search.typeText("\n") }
        sleep(4)  // let the map tiles load
        snapshot(app.screenshot(), "07-add-spot-map")
        app.buttons["Next"].tap()
        XCTAssertTrue(app.textFields["spotName"].waitForExistence(timeout: 5))
        app.textFields["spotName"].tap()
        app.textFields["spotName"].typeText("Castelldefels beach\n")
        sleep(4)
        snapshot(app.screenshot(), "08-add-spot-details")
    }

    /// WHE-561: the 1.4 store set, in any language, without English labels (identifiers and
    /// positions only). Free plan, Barcelona, 3 h drive, afternoon, day SHOTS_DAY (0…3) of the
    /// strip, a few starred spots for the Favorites tab. SHOTS_LANG=en|es|fr|pt-BR. STORE_SET=1.
    /// tools/store_captions.py then adds the captions.
    @MainActor
    func testStoreSet() throws {
        let env = ProcessInfo.processInfo.environment
        try XCTSkipUnless(env["STORE_SET"] == "1", "on demand")
        let lang = env["SHOTS_LANG"] ?? "en"
        func plist(_ json: String) -> String { "<" + json.utf8.map { String(format: "%02x", $0) }.joined() + ">" }
        let favorites = ["es-riumar-ebro-delta", "es-sant-marti-d-empuries", "es-l-escala-platja-dels-riells",
                         "es-castelldefels"]
        let app = XCUIApplication()
        app.launchArguments = [
            "-resetProfile",   // drops saved state; the arguments below win over it
            "-AppleLanguages", "(\(lang))", "-AppleLocale", lang.replacingOccurrences(of: "-", with: "_"),
            "-disclaimerAccepted", "YES",
            "-riderProfile", plist(#"{"weightKg":75,"kites":[9,12],"level":"intermediate"}"#),
            "-searchOptions", plist(#"{"start":{"name":"Barcelona","coordinate":{"latitude":41.3874,"longitude":2.1686}},"maxDriveMinutes":180,"day":"2000-01-01","slot":"afternoon","distanceMatters":false}"#),
            "-searchOrigin", "41.3874,2.1686",
            "-favoriteSpots", "(" + favorites.joined(separator: ",") + ")",
        ]   // no -unlockPro
        app.launch()
        let topSpot = app.buttons["topSpot"]
        func waitForResults() {
            let row = app.buttons["spotRow"].firstMatch
            let deadline = Date().addingTimeInterval(90)
            while !topSpot.exists && !row.exists && Date() < deadline { _ = topSpot.waitForExistence(timeout: 1) }
        }
        waitForResults()
        let day = env["SHOTS_DAY"] ?? "0"
        if day != "0" {
            XCTAssertTrue(app.buttons["day\(day)"].waitForExistence(timeout: 5))
            let before = topSpot.exists ? topSpot.label : ""
            app.buttons["day\(day)"].tap()
            sleep(2)
            waitForResults()
            // The old day's card stays, faded, until the new forecast lands: wait for a new
            // label that holds still for a few seconds.
            var last = "", stableSince = Date()
            let deadline = Date().addingTimeInterval(90)
            while Date() < deadline {
                let now = topSpot.exists ? topSpot.label : ""
                if now != last { last = now; stableSince = Date() }
                if !now.isEmpty && now != before && Date().timeIntervalSince(stableSince) > 4 { break }
                sleep(1)
            }
        }
        XCTAssertTrue(topSpot.exists, "no Go spot to show")
        sleep(3)  // let the cross-fade finish
        snapshot(app.screenshot(), "01-results")

        topSpot.tap()
        XCTAssertTrue(app.buttons["directions"].waitForExistence(timeout: 5))
        sleep(4)  // map tiles
        snapshot(app.screenshot(), "02-spot")

        app.buttons["scoreInfo"].tap()
        sleep(2)
        snapshot(app.screenshot(), "05-score")
        dismissSheet(app)
        sleep(2)

        app.swipeUp()
        sleep(2)
        snapshot(app.screenshot(), "03-hours")
        app.navigationBars.buttons.firstMatch.tap()   // back to the list
        sleep(1)

        app.buttons["riderChip"].tap()
        sleep(2)
        snapshot(app.screenshot(), "06-profile")
        dismissSheet(app)
        sleep(1)

        app.buttons["driveChip"].tap()
        XCTAssertTrue(app.sliders["driveSlider"].waitForExistence(timeout: 3))
        sleep(1)
        snapshot(app.screenshot(), "07-search")
        dismissSheet(app)
        sleep(1)

        app.tabBars.buttons.element(boundBy: 1).tap()
        if day != "0", app.buttons["day\(day)"].waitForExistence(timeout: 5) { app.buttons["day\(day)"].tap() }
        _ = app.descendants(matching: .any)["favoriteRow"].firstMatch.waitForExistence(timeout: 60)
        sleep(3)
        snapshot(app.screenshot(), "08-favorites")
    }

    /// WHE-74: the storm alert on a stormy past day (24 Aug 2026 from Barcelona: Saint-Cyprien
    /// 13–15 h, storm from 16 h). Needs the network (archived forecast), so it only runs on demand:
    /// TEST_RUNNER_STORM_SHOTS=1 xcodebuild test … -only-testing:WhereToKiteUITests/StoreScreenshotsTests/testStormAlert
    @MainActor
    func testStormAlert() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["STORM_SHOTS"] == "1", "on demand")
        func plist(_ json: String) -> String { "<" + json.utf8.map { String(format: "%02x", $0) }.joined() + ">" }
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(en)", "-disclaimerAccepted", "YES",
            "-riderProfile", plist(#"{"weightKg":75,"kites":[9,12],"level":"intermediate"}"#),
            "-searchOptions", plist(#"{"start":{"name":"Barcelona","coordinate":{"latitude":41.3874,"longitude":2.1686}},"maxDriveMinutes":180,"day":"2026-08-24","slot":"afternoon","distanceMatters":false}"#),
            "-searchDay", "2026-08-24", "-searchOrigin", "41.3874,2.1686",
        ]
        app.launch()
        let topSpot = app.buttons["topSpot"]
        XCTAssertTrue(topSpot.waitForExistence(timeout: 60), "results never loaded")
        XCTAssertTrue(topSpot.label.contains("Storm from"), topSpot.label)
        sleep(1)
        snapshot(app.screenshot(), "storm-results")
        topSpot.tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH 'Storm from'")).firstMatch.exists
                      || app.otherElements["stormAlertDetail"].exists)
        sleep(3)  // map tiles
        snapshot(app.screenshot(), "storm-spot")
    }

    /// WHE-152 / WHE-225: the spot page's wind chart and "Wind hour by hour", without per-hour
    /// grades, on this week's live forecast (the first day with a spot to open), or on a fixed
    /// past day with HOURLY_DAY=yyyy-MM-dd. HOURLY_LANG=es|fr for a translation. HOURLY_SHOTS=1.
    @MainActor
    func testSpotHourByHour() throws {
        let env = ProcessInfo.processInfo.environment
        try XCTSkipUnless(env["HOURLY_SHOTS"] == "1", "on demand")
        func plist(_ json: String) -> String { "<" + json.utf8.map { String(format: "%02x", $0) }.joined() + ">" }
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(\(env["HOURLY_LANG"] ?? "en"))", "-disclaimerAccepted", "YES",
            "-riderProfile", plist(#"{"weightKg":75,"kites":[9,12],"level":"intermediate"}"#),
            "-searchOrigin", "41.3874,2.1686",
        ] + (env["HOURLY_DAY"].map { ["-searchDay", $0] } ?? [])
        app.launch()
        let topSpot = app.buttons["topSpot"]
        let noSpot = app.descendants(matching: .any)["noSpot"]
        func waitForResult() {
            let deadline = Date().addingTimeInterval(60)
            while !topSpot.exists && !noSpot.exists && Date() < deadline { _ = topSpot.waitForExistence(timeout: 1) }
        }
        waitForResult()
        var day = 1
        while !topSpot.exists && day < 7 {
            app.buttons["day\(day)"].tap()
            sleep(1)
            waitForResult()
            day += 1
        }
        XCTAssertTrue(topSpot.exists, "no spot to open this week")
        topSpot.tap()
        _ = app.buttons["directions"].waitForExistence(timeout: 5)   // language-proof
        sleep(2)
        app.swipeUp()
        sleep(1)
        snapshot(app.screenshot(), "hourly-chart")
        app.swipeUp()
        sleep(1)
        snapshot(app.screenshot(), "hourly-rows")
        app.swipeUp()
        app.swipeUp()
        sleep(1)
        XCTAssertFalse(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'beach direction isn'")).firstMatch.exists)
        snapshot(app.screenshot(), "hourly-bottom")
    }

    /// WHE-75: an advanced rider on 14 May 2026 (Ponent): Segur de Calafell gets W at ~110°,
    /// side-offshore, and shows the side-offshore warning. SIDE_OFFSHORE_SHOTS=1.
    @MainActor
    func testSideOffshoreWarning() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["SIDE_OFFSHORE_SHOTS"] == "1", "on demand")
        func plist(_ json: String) -> String { "<" + json.utf8.map { String(format: "%02x", $0) }.joined() + ">" }
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(en)", "-disclaimerAccepted", "YES",
            "-riderProfile", plist(#"{"weightKg":75,"kites":[9,12],"level":"advanced"}"#),
            "-searchDay", "2026-05-14", "-searchOrigin", "41.3874,2.1686",
        ]
        app.launch()
        XCTAssertTrue(app.buttons["topSpot"].waitForExistence(timeout: 90), "results never loaded")
        let warned = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Side-offshore: stay upwind'")).firstMatch
        for _ in 0..<6 where !warned.isHittable { app.swipeUp() }
        XCTAssertTrue(warned.exists, "no side-offshore warning in the list")
        sleep(1)
        snapshot(app.screenshot(), "side-offshore-results")
        warned.tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        sleep(3)  // map tiles
        snapshot(app.screenshot(), "side-offshore-spot")
    }

    /// WHE-238: the top spot's page on DOUBT_DAY (yyyy-MM-dd, live forecast) from Barcelona,
    /// 3 h drive: the "models disagree" note when the grade is held back, the model band and the
    /// models under the chart. DOUBT_SHOTS=1, DOUBT_NAME names the shots, DOUBT_LANG=es|fr.
    @MainActor
    func testModelDoubt() throws {
        let env = ProcessInfo.processInfo.environment
        try XCTSkipUnless(env["DOUBT_SHOTS"] == "1", "on demand")
        let day = try XCTUnwrap(env["DOUBT_DAY"])
        let name = env["DOUBT_NAME"] ?? "doubt"
        func plist(_ json: String) -> String { "<" + json.utf8.map { String(format: "%02x", $0) }.joined() + ">" }
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(\(env["DOUBT_LANG"] ?? "en"))", "-disclaimerAccepted", "YES",
            "-riderProfile", plist(#"{"weightKg":75,"kites":[9,12],"level":"intermediate"}"#),
            "-searchOptions", plist(#"{"start":{"name":"Barcelona","coordinate":{"latitude":41.3874,"longitude":2.1686}},"maxDriveMinutes":180,"day":"\#(day)","slot":"\#(env["DOUBT_SLOT"] ?? "afternoon")","distanceMatters":false}"#),
            "-searchDay", day, "-searchOrigin", "41.3874,2.1686",
        ]
        app.launch()
        let topSpot = app.buttons["topSpot"]
        XCTAssertTrue(topSpot.waitForExistence(timeout: 90), "results never loaded")
        sleep(1)
        if let spot = env["DOUBT_SPOT"] {
            // A named spot further down the list (WHE-242).
            let row = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", spot)).firstMatch
            for _ in 0..<8 where !(row.exists && row.isHittable) { app.swipeUp() }
            if !row.exists {
                // Not kiteable spots sit in a folded list at the bottom.
                app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Not kiteable")).firstMatch.tap()
                for _ in 0..<8 where !(row.exists && row.isHittable) { app.swipeUp() }
            }
            row.tap()
        } else {
            topSpot.tap()
        }
        _ = app.buttons["directions"].waitForExistence(timeout: 5)
        sleep(3)  // map tiles
        snapshot(app.screenshot(), "\(name)-top")
        // WHE-243: the full-screen map at DOUBT_MAP_POS (0…1 along the hour slider).
        if let pos = env["DOUBT_MAP_POS"].flatMap(Double.init) {
            app.descendants(matching: .any)["spotMapHero"].firstMatch.tap()
            let slider = app.sliders.firstMatch
            if slider.waitForExistence(timeout: 5) { slider.adjust(toNormalizedSliderPosition: CGFloat(pos)) }
            sleep(4)  // map tiles
            snapshot(app.screenshot(), "\(name)-map")
            app.buttons["spotMapClose"].tap()
            sleep(1)
        }
        app.swipeUp()
        sleep(1)
        snapshot(app.screenshot(), "\(name)-chart")
        app.swipeUp()
        sleep(1)
        snapshot(app.screenshot(), "\(name)-hours")
        // WHE-243: open the first hour whose models disagree.
        let split = app.otherElements.matching(NSPredicate(format: "identifier == 'hourRow' AND label CONTAINS 'Models:'")).firstMatch
        if split.exists {
            if !split.isHittable { app.swipeUp() }
            split.tap()
            sleep(1)
            snapshot(app.screenshot(), "\(name)-open")
        }
    }

    /// Closes the open sheet by dragging it down: no localized "Done" label to look for.
    @MainActor
    private func dismissSheet(_ app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)))
    }

    @MainActor
    private func snapshot(_ shot: XCUIScreenshot, _ name: String) {
        let a = XCTAttachment(screenshot: shot)
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }
}
