import XCTest

/// Walks the main flow end to end against the live forecast API:
/// onboarding → Kite tab (search runs on its own) → spot detail → map → options → My spots → Me.
final class SmokeTests: XCTestCase {
    @MainActor
    func testMainFlow() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchOrigin", "41.3874,2.1686"]   // Barcelona: the simulator may have no location
        app.launch()

        // Onboarding (first launch only).
        let start = app.buttons["Start"]
        XCTAssertTrue(start.waitForExistence(timeout: 5), "onboarding not shown on first launch")
        snapshot(app, "1-onboarding")
        acceptTerms(app)
        start.tap()

        // The Kite tab searches straight away; no extra tap needed.
        XCTAssertTrue(app.buttons["riderChip"].waitForExistence(timeout: 5))
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        let topSpot = app.buttons["topSpot"]
        let noSpot = app.descendants(matching: .any)["noSpot"]
        func waitForResult(_ seconds: TimeInterval) -> Bool {
            let deadline = Date().addingTimeInterval(seconds)
            while !topSpot.exists && !noSpot.exists && Date() < deadline { _ = topSpot.waitForExistence(timeout: 1) }
            return topSpot.exists || noSpot.exists
        }
        XCTAssertTrue(waitForResult(45), "results never loaded")
        sleep(1)
        snapshot(app, "2-kite")

        // No wind today? Flip through the week until there's a verdict to open.
        var day = 1
        while !topSpot.exists && day < 7 {
            app.buttons["day\(day)"].tap()
            let searching = app.activityIndicators["searching"]
            _ = searching.waitForExistence(timeout: 3)
            let done = NSPredicate(format: "exists == false")
            _ = XCTWaiter.wait(for: [expectation(for: done, evaluatedWith: searching)], timeout: 40)
            XCTAssertTrue(waitForResult(30), "results never loaded for day \(day)")
            day += 1
        }
        if day > 1 && topSpot.exists {
            sleep(1)
            snapshot(app, "2b-kite-verdict")
        }

        if topSpot.exists {
            topSpot.tap()
            XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
            sleep(2)  // let the map tiles load
            snapshot(app, "3-detail")
            // How the score works, and the rider's weights.
            let info = app.buttons["scoreInfo"]
            if info.waitForExistence(timeout: 3) {
                info.tap()
                XCTAssertTrue(app.navigationBars["How is this scored?"].waitForExistence(timeout: 3))
                sleep(1)
                snapshot(app, "3b-score-info")
                let weights = app.buttons["What matters to you"]
                app.swipeUp()
                if weights.waitForExistence(timeout: 3) {
                    weights.tap()
                    sleep(1)
                    snapshot(app, "3c-weights")
                    app.navigationBars.buttons.firstMatch.tap()
                }
                app.buttons["Done"].tap()
                sleep(1)
            }
            app.swipeUp()
            snapshot(app, "4-detail-hourly")
            app.navigationBars.buttons.firstMatch.tap()

            // Runners-up on the map.
            app.swipeUp()
            let mapSegment = app.buttons["Map"]
            if mapSegment.waitForExistence(timeout: 3) {
                mapSegment.tap()
                sleep(3)
                snapshot(app, "5-map")
            }
            app.swipeDown()
            app.swipeDown()
        }

        // Search options: max drive goes up to 10 h.
        app.buttons["driveChip"].tap()
        let slider = app.sliders["driveSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 3))
        slider.adjust(toNormalizedSliderPosition: 1)
        XCTAssertEqual(slider.value as? String, "10 h")
        snapshot(app, "6-options")
        app.buttons["Done"].tap()
        // Flat water, good weather only (WHE-221): its own tile says so.
        app.buttons["conditionsChip"].tap()
        let water = app.segmentedControls["waterPicker"]
        if !water.isHittable { app.swipeUp() }
        XCTAssertTrue(water.waitForExistence(timeout: 3))
        water.buttons["Flat"].tap()
        app.segmentedControls["weatherPicker"].buttons["Good weather only"].tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["conditionsChip"].label.contains("Flat · Good weather"))
        app.buttons["conditionsChip"].tap()
        if !water.isHittable { app.swipeUp() }
        water.buttons["Either"].tap()
        app.segmentedControls["weatherPicker"].buttons["Any weather"].tap()
        app.buttons["Done"].tap()

        // Profile is editable from the search screen…
        app.buttons["riderChip"].tap()
        XCTAssertTrue(app.navigationBars["Rider profile"].waitForExistence(timeout: 3))
        app.buttons["Done"].tap()

        // …and lives in its own tab.
        app.tabBars.buttons["My spots"].tap()
        sleep(1)
        snapshot(app, "7-my-spots")
        app.tabBars.buttons["Me"].tap()
        XCTAssertTrue(app.navigationBars["Me"].waitForExistence(timeout: 3))
        snapshot(app, "8-me")
        // WHE-280: Me is a short list; the profile editor sits behind "Your profile".
        app.buttons["meProfile"].tap()
        XCTAssertTrue(app.navigationBars["Rider profile"].waitForExistence(timeout: 3))
        app.swipeUp()
        sleep(1)
        snapshot(app, "8b-me-weights")
    }

    /// WHE-160: the offshore choice sits under the level; beginners get none, and a level
    /// change puts the new level's default back.
    @MainActor
    func testOffshoreChoiceFollowsLevel() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchOrigin", "41.3874,2.1686"]
        app.launch()
        let start = app.buttons["Start"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        acceptTerms(app)
        start.tap()
        XCTAssertTrue(app.buttons["riderChip"].waitForExistence(timeout: 5))
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }
        app.buttons["riderChip"].tap()
        XCTAssertTrue(app.navigationBars["Rider profile"].waitForExistence(timeout: 3))
        app.swipeUp()

        let sideShore = app.buttons["offshore-sideShoreOnly"]
        let sideOff = app.buttons["offshore-sideOffshore"]
        // Starter profile: intermediate, side-shore only.
        XCTAssertTrue(sideShore.waitForExistence(timeout: 3))
        XCTAssertTrue(sideShore.isSelected)
        sideOff.tap()
        XCTAssertTrue(sideOff.isSelected)
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'a little from the land'")).firstMatch.exists)
        snapshot(app, "offshore-intermediate")
        // Each level says what the rider can do.
        XCTAssertTrue(app.buttons["level-beginner"].label.contains("not upwind yet"))

        app.buttons["level-beginner"].tap()
        XCTAssertFalse(sideOff.waitForExistence(timeout: 1), "beginners get no choice")
        app.buttons["level-advanced"].tap()
        XCTAssertTrue(sideOff.waitForExistence(timeout: 3))
        XCTAssertTrue(sideOff.isSelected, "advanced default")
        snapshot(app, "offshore-advanced")
        app.buttons["level-intermediate"].tap()
        XCTAssertTrue(sideShore.isSelected, "level change resets to the level's default")
    }

    /// The "How is this scored?" sheet, opened from any spot (calm days have no top spot).
    @MainActor
    func testScoreInfo() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchDay", "2026-10-03",   // a windy day near Barcelona
                                "-searchOrigin", "41.3874,2.1686"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        // The windy spots that day are ~2 h away.
        app.buttons["driveChip"].tap()
        let slider = app.sliders["driveSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 3))
        slider.adjust(toNormalizedSliderPosition: 1)
        app.buttons["Done"].tap()

        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        if !topSpot.exists && !row.exists { app.swipeUp(); _ = row.waitForExistence(timeout: 5) }
        (topSpot.exists ? topSpot : row).tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        app.buttons["scoreInfo"].tap()
        XCTAssertTrue(app.navigationBars["How is this scored?"].waitForExistence(timeout: 3))
        sleep(1)
        snapshot(app, "score-info")
        app.swipeUp()
        snapshot(app, "score-info-2")
    }

    /// WHE-142: with a flat / wavy choice the search already has wave height, and the spot
    /// page shows it as a Waves tile under the window and drive.
    @MainActor
    func testWavesTile() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchOrigin", "41.3874,2.1686"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        app.buttons["conditionsChip"].tap()
        let water = app.segmentedControls["waterPicker"]
        if !water.isHittable { app.swipeUp() }
        XCTAssertTrue(water.waitForExistence(timeout: 3))
        water.buttons["Wavy"].tap()
        app.buttons["Done"].tap()

        // Castelldefels: a sea spot, so the search fetched its waves.
        let spot = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Castelldefels'")).firstMatch
        let notKiteable = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Not kiteable'")).firstMatch
        let deadline = Date().addingTimeInterval(90)
        while !spot.exists && !notKiteable.exists && Date() < deadline { _ = spot.waitForExistence(timeout: 1) }
        if !spot.exists && notKiteable.exists {   // a calm day folds it away
            for _ in 0..<6 where !notKiteable.isHittable { app.swipeUp() }
            notKiteable.tap()
            _ = spot.waitForExistence(timeout: 3)
        }
        for _ in 0..<8 where !spot.isHittable { app.swipeUp() }
        spot.tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        let tile = app.descendants(matching: .any)["wavesFact"].firstMatch
        XCTAssertTrue(tile.waitForExistence(timeout: 3), "Waves tile missing")
        XCTAssertTrue(tile.label.contains(" m · "), tile.label)
        // WHE-554: the sky beside it, from the codes every search already has.
        XCTAssertTrue(app.descendants(matching: .any)["weatherFact"].firstMatch.exists, "Weather tile missing")
        sleep(1)
        snapshot(app, "waves-tile")
    }

    /// WHE-302: the "Before you go" box, from debug sample lines on Castelldefels (never in the
    /// real catalogue until Spot improvement's sourced lines land).
    @MainActor
    func testBeforeYouGoBox() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-beforeYouGoSamples", "YES",
                               "-searchDay", "2026-10-03", "-searchOrigin", "41.3874,2.1686"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        let spot = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Castelldefels'")).firstMatch
        let notKiteable = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Not kiteable'")).firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !spot.exists && !notKiteable.exists && Date() < deadline { _ = spot.waitForExistence(timeout: 1) }
        if !spot.exists && notKiteable.exists {   // a calm day folds it away
            for _ in 0..<6 where !notKiteable.isHittable { app.swipeUp() }
            notKiteable.tap()
            _ = spot.waitForExistence(timeout: 3)
        }
        for _ in 0..<8 where !spot.isHittable { app.swipeUp() }
        spot.tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        let box = app.descendants(matching: .any)["beforeYouGo"].firstMatch
        for _ in 0..<8 where !(box.exists && box.isHittable) { app.swipeUp() }
        XCTAssertTrue(box.exists, "Before you go box missing")
        XCTAssertTrue(box.label.contains("Sample: intermediate riders and up."), box.label)
        snapshot(app, "before-you-go")
    }

    /// WHE-151: a start point in the US (where App Review tests) says what the app covers
    /// instead of "allow a longer drive".
    @MainActor
    func testOutsideCoverageExplains() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchOrigin", "37.3349,-122.0090"]   // Cupertino
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }
        let noSpot = app.descendants(matching: .any)["noSpot"]
        XCTAssertTrue(noSpot.waitForExistence(timeout: 30), "no empty-state card")
        // WHE-255: the covered areas now come from the catalogue ("Europe, Australia, Morocco, …").
        XCTAssertTrue(noSpot.label.contains("Outside the area we cover"), noSpot.label)
        XCTAssertTrue(noSpot.label.contains("Europe") && noSpot.label.contains("Morocco"), noSpot.label)
        // WHE-315: the US is only partly covered, so the message says where.
        XCTAssertTrue(noSpot.label.contains("Outer Banks"), noSpot.label)
        snapshot(app, "outside-coverage")
    }

    /// The spot page names the working kites and the wind chart switches between the
    /// starter quiver's 9 and 12 m (today's forecast near Barcelona; any spot will do).
    @MainActor
    func testKiteSwitchOnWindChart() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchOrigin", "41.3874,2.1686"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }
        app.buttons["driveChip"].tap()
        let slider = app.sliders["driveSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 3))
        slider.adjust(toNormalizedSliderPosition: 1)
        app.buttons["Done"].tap()

        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        if !topSpot.exists && !row.exists { app.swipeUp(); _ = row.waitForExistence(timeout: 5) }
        (topSpot.exists ? topSpot : row).tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        // WHE-312: the chart is open again, above the hour table.
        let picker = app.segmentedControls["chartKitePicker"]
        var swipes = 0
        while !picker.isHittable && swipes < 6 { app.swipeUp(); swipes += 1 }
        XCTAssertTrue(picker.waitForExistence(timeout: 3))
        sleep(1)
        snapshot(app, "kite-chart-default")
        let other = picker.buttons.allElementsBoundByIndex.first { !$0.isSelected }
        XCTAssertNotNil(other)
        other?.tap()
        XCTAssertTrue(other?.isSelected ?? false)
        sleep(1)
        snapshot(app, "kite-chart-other")
        // WHE-312: each hour carries its dot, and the legend sits under the table.
        let legend = app.descendants(matching: .any)["hourQualityLegend"]
        swipes = 0
        while !legend.exists && swipes < 4 { app.swipeUp(); swipes += 1 }
        XCTAssertTrue(app.otherElements.matching(NSPredicate(format: "identifier == 'hourRow' AND (label CONTAINS ', good,' OR label CONTAINS ', marginal,' OR label CONTAINS ', not kiteable,')")).firstMatch.exists)
        snapshot(app, "hour-dots")
    }

    /// WHE-156: the spot page's map shows the wind against the beach; a tap opens it full
    /// screen with an hour slider that turns the arrow.
    @MainActor
    func testSpotMapFullScreen() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchDay", "2026-10-03",
                                "-searchOrigin", "41.3874,2.1686"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        if !topSpot.exists && !row.exists { app.swipeUp(); _ = row.waitForExistence(timeout: 5) }
        (topSpot.exists ? topSpot : row).tap()

        let hero = app.descendants(matching: .any)["spotMapHero"]
        XCTAssertTrue(hero.waitForExistence(timeout: 5))
        sleep(2)
        snapshot(app, "spot-map-hero")
        hero.tap()

        let close = app.buttons["spotMapClose"]
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        let hour = app.descendants(matching: .any)["spotMapHour"]
        XCTAssertTrue(hour.exists)
        sleep(2)
        snapshot(app, "spot-map-full")
        let slider = app.sliders["spotMapHourSlider"]
        if slider.exists {
            // Drag end to end: adjust(toNormalizedSliderPosition:) reads the slider's value as
            // a fraction, and ours reads "14:00", so it sometimes didn't move (WHE-233).
            let start = slider.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.5))
            let end = slider.coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.5))
            end.press(forDuration: 0.1, thenDragTo: start)
            let first = hour.label
            start.press(forDuration: 0.1, thenDragTo: end)
            XCTAssertNotEqual(hour.label, first, "moving the slider should change the hour")
            sleep(1)
            snapshot(app, "spot-map-full-last-hour")
        }
        app.buttons["Map"].tap()
        sleep(2)
        snapshot(app, "spot-map-standard")
        close.tap()
        XCTAssertTrue(hero.waitForExistence(timeout: 3))
    }

    /// WHE-306: star a spot on its page, find it in the Favorites tab, unstar it there.
    /// WHE-557: Me → Go alerts switch asks for notifications, stays on, and the check runs.
    @MainActor
    func testGoAlertsSwitch() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-searchOrigin", "41.3874,2.1686", "-AppleLanguages", "(en)"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allowLocation = springboard.buttons["Allow While Using App"]
        if allowLocation.waitForExistence(timeout: 4) { allowLocation.tap() }

        app.tabBars.buttons["Me"].tap()
        let toggle = app.switches["goAlertsToggle"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "0", "alerts start off")
        toggle.switches.firstMatch.tap()
        let allow = springboard.buttons["Allow"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }
        let on = NSPredicate(format: "value == '1'")
        expectation(for: on, evaluatedWith: toggle)
        waitForExpectations(timeout: 5)
        snapshot(app, "go-alerts-on")

        app.buttons["debugGoCheck"].tap()
        let done = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Sent:' OR label == 'No Go today or tomorrow'")).firstMatch
        XCTAssertTrue(done.waitForExistence(timeout: 90), "the Go check never finished")
        snapshot(app, "go-alerts-checked")
    }

    @MainActor
    func testFavorites() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchDay", "2026-10-03",
                                "-searchOrigin", "41.3874,2.1686", "-AppleLanguages", "(en)"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        app.tabBars.buttons["Favorites"].tap()
        XCTAssertTrue(app.staticTexts["No favorites yet"].waitForExistence(timeout: 5))
        snapshot(app, "favorites-empty")
        app.tabBars.buttons["Kite"].tap()

        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        (topSpot.exists ? topSpot : row).tap()
        let star = app.buttons["favoriteButton"]
        XCTAssertTrue(star.waitForExistence(timeout: 5))
        XCTAssertEqual(star.label, "Add to favorites")
        star.tap()
        XCTAssertEqual(star.label, "Remove from favorites")
        snapshot(app, "favorites-starred")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.tabBars.buttons["Favorites"].tap()
        let fav = app.buttons["favoriteRow"].firstMatch
        XCTAssertTrue(fav.waitForExistence(timeout: 30), "the starred spot isn't in Favorites")
        sleep(1)
        snapshot(app, "favorites-list")
        fav.tap()
        XCTAssertTrue(star.waitForExistence(timeout: 5))
        XCTAssertEqual(star.label, "Remove from favorites")
        star.tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["No favorites yet"].waitForExistence(timeout: 5))
    }

    /// Pull the Kite tab down, type a spot's name, open it (WHE-555). Tarifa is far beyond a
    /// 1 h drive from Barcelona, so its page is scored on its own.
    @MainActor
    func testSpotSearch() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchOrigin", "41.3874,2.1686", "-AppleLanguages", "(en)"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        let row = app.buttons["spotRow"].firstMatch, topSpot = app.buttons["topSpot"]
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        snapshot(app, "search-hidden")
        let field = app.searchFields["Find a spot"]
        if !field.isHittable { app.scrollViews.firstMatch.swipeDown() }
        XCTAssertTrue(field.waitForExistence(timeout: 5), "no search field after pulling down")
        snapshot(app, "search-pulled")
        field.tap()
        field.typeText("tarifa")
        let found = app.buttons["spotSearchRow"].firstMatch
        XCTAssertTrue(found.waitForExistence(timeout: 5), "no spot found for 'tarifa'")
        snapshot(app, "search-typed")
        found.tap()
        let star = app.buttons["favoriteButton"]
        XCTAssertTrue(star.waitForExistence(timeout: 60), "the found spot's page didn't open")
        sleep(1)
        snapshot(app, "search-spot-page")
    }

    /// Each not-kiteable row ends with a one-word reason (WHE-219). 24 Aug 2026 had storms
    /// near Barcelona in the afternoon, so the list holds safety reasons too.
    @MainActor
    func testNoGoRowsSayWhy() throws {
        func plist(_ json: String) -> String { "<" + json.utf8.map { String(format: "%02x", $0) }.joined() + ">" }
        let app = XCUIApplication()
        app.launchArguments = [
            "-disclaimerAccepted", "YES",
            "-riderProfile", plist(#"{"weightKg":75,"kites":[9,12],"level":"intermediate"}"#),
            "-searchOptions", plist(#"{"start":{"name":"Barcelona","coordinate":{"latitude":41.3874,"longitude":2.1686}},"maxDriveMinutes":180,"day":"2026-08-24","slot":"afternoon","distanceMatters":false}"#),
            "-searchDay", "2026-08-24", "-searchOrigin", "41.3874,2.1686",
        ]
        app.launch()
        let list = app.buttons.containing(NSPredicate(format: "label BEGINSWITH 'Not kiteable'")).firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !list.exists && Date() < deadline {
            app.swipeUp()
            _ = list.waitForExistence(timeout: 2)
        }
        XCTAssertTrue(list.exists, "no Not kiteable list")
        list.tap()
        let row = app.buttons["noGoRow"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        let words = ["Too late", "Storm", "Banned", "Offshore", "Dark", "Too light", "Too strong", "Tide", "No data", "Poor"]
        let rows = app.buttons.matching(identifier: "noGoRow").allElementsBoundByIndex
        for r in rows where r.isHittable {
            XCTAssertTrue(words.contains { r.label.contains($0) }, "row without a reason: \(r.label)")
        }
        app.swipeUp()
        sleep(1)
        snapshot(app, "nogo-reasons")
    }

    /// The WhereToKite server doesn't answer (seen in Spain on weekend afternoons): the
    /// forecasts come straight from Open-Meteo and the search still shows spots.
    @MainActor
    func testSearchWithoutServer() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-unreachableServer", "YES",
                                "-searchDay", "2026-10-03", "-searchOrigin", "41.3874,2.1686"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(40)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        if !topSpot.exists && !row.exists { app.swipeUp(); _ = row.waitForExistence(timeout: 5) }
        XCTAssertTrue(topSpot.exists || row.exists, "no spots without the server")
    }

    /// An archived day is labelled with its own date (it used to say "Today"), and the Kite
    /// screen and spot detail hold up at an accessibility text size. The date is checked on the
    /// spot page: the Kite tab no longer repeats the search in a sentence (WHE-274).
    @MainActor
    func testSearchedDayLabelAndLargeText() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchDay", "2026-10-03", "-searchOrigin", "41.3874,2.1686",
                               "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
        app.launch()
        let start = app.buttons["Start"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        snapshot(app, "xl-onboarding")
        acceptTerms(app)
        start.tap()
        let topSpot = app.buttons["topSpot"], spotRow = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !spotRow.exists && Date() < deadline { _ = spotRow.waitForExistence(timeout: 1) }
        XCTAssertTrue(topSpot.exists || spotRow.exists, "no spots on 3 Oct")
        sleep(1)
        snapshot(app, "xl-kite")
        app.swipeUp()
        sleep(1)
        snapshot(app, "xl-rows")   // the spot rows: score, name and meta line readable (WHE-273)
        app.swipeDown()
        let row = topSpot.exists ? topSpot : spotRow
        if !row.isHittable { app.swipeUp() }
        row.tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        let header = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Oct'")).firstMatch
        XCTAssertTrue(header.waitForExistence(timeout: 5))
        XCTAssertFalse(header.label.contains("Today"), header.label)
        XCTAssertTrue(header.label.contains("3"), header.label)
        sleep(2)
        snapshot(app, "xl-detail")
    }

    /// v1 free plan (no visible Pro): terms must be accepted, four days, drives up to 3 h,
    /// no weights and no Pro anywhere, About reachable.
    @MainActor
    func testFreePlanLimits() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-searchOrigin", "41.3874,2.1686"]   // no -unlockPro
        app.launch()
        let start = app.buttons["Start"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertFalse(start.isEnabled, "Start must wait for the terms")
        acceptTerms(app)
        XCTAssertTrue(start.isEnabled)
        start.tap()

        // Four days, no locked days.
        XCTAssertTrue(app.buttons["day3"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["day4"].exists)
        // Four sessions: no Evening any more (WHE-216), the rider's own hours instead.
        for slot in ["morning", "afternoon", "fullDay", "custom"] {
            XCTAssertTrue(app.buttons["slot-\(slot)"].exists, "missing session \(slot)")
        }
        XCTAssertFalse(app.buttons["slot-evening"].exists)

        // My hours: the first tap selects it, a second one opens the From / Until editor in place.
        app.buttons["slot-morning"].tap()
        app.buttons["slot-custom"].tap()
        let editor = app.descendants(matching: .any)["customHoursEditor"].firstMatch
        XCTAssertFalse(editor.waitForExistence(timeout: 1), "the first tap must only select My hours")
        app.buttons["slot-custom"].tap()
        XCTAssertTrue(editor.waitForExistence(timeout: 3), "My hours editor didn't open")
        let from = app.steppers["customFrom"]
        let before = app.buttons["slot-custom"].label
        from.buttons.element(boundBy: 1).tap()   // increment
        XCTAssertNotEqual(app.buttons["slot-custom"].label, before, "the session's hours didn't follow the editor")
        snapshot(app, "my-hours-inline")
        app.otherElements["PopoverDismissRegion"].firstMatch.tap()
        XCTAssertFalse(editor.waitForExistence(timeout: 1))

        // The drive slider stops at 3 h, without a Pro hint.
        app.buttons["driveChip"].tap()
        let slider = app.sliders["driveSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 3))
        slider.adjust(toNormalizedSliderPosition: 1)
        XCTAssertEqual(slider.value as? String, "3 h")
        XCTAssertFalse(app.staticTexts["Drives up to 10 h"].exists)
        snapshot(app, "free-options")
        app.buttons["Done"].tap()

        // No weights, no Pro; About is there.
        app.tabBars.buttons["Me"].tap()
        app.swipeUp()
        XCTAssertFalse(app.staticTexts["What matters to you"].exists)
        XCTAssertFalse(app.descendants(matching: .any)["Pro feature"].exists)
        snapshot(app, "free-me")
        app.buttons["about"].tap()
        XCTAssertTrue(app.navigationBars["About"].waitForExistence(timeout: 3))
        snapshot(app, "about")
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["meReportIssue"].tap()
        XCTAssertTrue(app.navigationBars["Report an issue"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.descendants(matching: .any)["missingSpotName"].exists)   // default: a missing spot
        snapshot(app, "report-issue")
        app.buttons["Cancel"].tap()
    }

    /// WHE-240: a Pro rider picks one forecast model in Me; the spot page says so under the chart.
    @MainActor
    func testWindModelChoice() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProfile", "-unlockPro", "-searchDay", "2026-10-03",
                                "-searchOrigin", "41.3874,2.1686", "-AppleLanguages", "(en)"]
        app.launch()
        acceptTerms(app)
        app.buttons["Start"].tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 4) { allow.tap() }

        app.tabBars.buttons["Me"].tap()
        app.buttons["meProfile"].tap()
        let gfs = app.buttons["windModel-gfs"]
        var tries = 0
        while !gfs.isHittable && tries < 5 { app.swipeUp(); tries += 1 }
        XCTAssertTrue(gfs.exists, "model picker missing")
        gfs.tap()
        sleep(1)
        snapshot(app, "model-picker")

        app.tabBars.buttons["Kite"].tap()
        app.buttons["driveChip"].tap()
        let slider = app.sliders["driveSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 3))
        slider.adjust(toNormalizedSliderPosition: 1)
        app.buttons["Done"].tap()
        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let deadline = Date().addingTimeInterval(60)
        while !topSpot.exists && !row.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        if !topSpot.exists && !row.exists { app.swipeUp(); _ = row.waitForExistence(timeout: 5) }
        (topSpot.exists ? topSpot : row).tap()
        XCTAssertTrue(app.buttons["Directions"].waitForExistence(timeout: 5))
        let caption = app.staticTexts["chartModels"]
        tries = 0
        while !caption.isHittable && tries < 6 { app.swipeUp(); tries += 1 }
        XCTAssertTrue(caption.label.contains("GFS only"), caption.label)
        snapshot(app, "model-spot-page")
    }

    /// WHE-325: Directions offers the three maps apps, at normal and
    /// accessibility text sizes. Snapshots: directions, directions-xl.
    @MainActor
    func testDirectionsChoice() throws {
        for (name, size) in [("directions", "UICTContentSizeCategoryL"), ("directions-xl", "UICTContentSizeCategoryAccessibilityL")] {
            let app = XCUIApplication()
            app.launchArguments = ["-resetProfile", "-unlockPro", "-searchDay", "2026-10-03", "-searchOrigin", "41.3874,2.1686",
                                   "-UIPreferredContentSizeCategoryName", size]
            app.launch()
            acceptTerms(app)
            app.buttons["Start"].tap()
            let topSpot = app.buttons["topSpot"], spotRow = app.buttons["spotRow"].firstMatch
            let deadline = Date().addingTimeInterval(60)
            while !topSpot.exists && !spotRow.exists && Date() < deadline { _ = spotRow.waitForExistence(timeout: 1) }
            let row = topSpot.exists ? topSpot : spotRow
            if !row.isHittable { app.swipeUp() }
            row.tap()
            let directions = app.buttons["directions"]
            XCTAssertTrue(directions.waitForExistence(timeout: 5))
            directions.tap()
            XCTAssertTrue(app.buttons["Waze"].waitForExistence(timeout: 3))
            sleep(1)
            snapshot(app, name)
            app.terminate()
        }
    }

    @MainActor
    private func snapshot(_ app: XCUIApplication, _ name: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    /// Ticks the onboarding terms checkbox (a toggle: not a plain button; may need scrolling).
    @MainActor
    func acceptTerms(_ app: XCUIApplication) {
        let box = app.descendants(matching: .any)["acceptTerms"].firstMatch
        XCTAssertTrue(box.waitForExistence(timeout: 5), "terms checkbox missing")
        var tries = 0
        while !box.isHittable && tries < 4 { app.swipeUp(); tries += 1 }
        box.tap()
    }
}
