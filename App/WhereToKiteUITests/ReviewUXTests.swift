import XCTest

/// Throwaway reviewer walkthrough (WHE-270). Free plan, new rider: onboarding → home/results →
/// spot page (+ map) → every tab. Screenshots go to $SHOTS_DIR/<REVIEW_TAG>-NN-name.png.
/// Env (TEST_RUNNER_ prefix): REVIEW_TAG, REVIEW_LANG (en/es/fr), REVIEW_ORIGIN (lat,lon),
/// REVIEW_DAY (yyyy-mm-dd), REVIEW_TEXT (content size), REVIEW_OFFLINE (1), REVIEW_DARK (1),
/// REVIEW_SHORT (1 = home/results only).
final class ReviewUXTests: XCTestCase {
    var env: [String: String] { ProcessInfo.processInfo.environment }
    var n = 0

    @MainActor
    func testRiderWalk() throws {
        let app = XCUIApplication()
        let lang = env["REVIEW_LANG"] ?? "en"
        var args = ["-resetProfile", "-resetUserSpots", "-searchOrigin", env["REVIEW_ORIGIN"] ?? "41.3874,2.1686",
                    "-AppleLanguages", "(\(lang))",
                    "-AppleLocale", ["en": "en_GB", "es": "es_ES", "fr": "fr_FR", "de": "de_DE", "nl": "nl_NL", "pt-BR": "pt_BR"][lang] ?? "en_GB"]
        if let d = env["REVIEW_DAY"], !d.isEmpty { args += ["-searchDay", d] }
        if let t = env["REVIEW_TEXT"], !t.isEmpty { args += ["-UIPreferredContentSizeCategoryName", t] }
        if env["REVIEW_OFFLINE"] == "1" { args += ["-unreachableServer", "YES"] }
        app.launchArguments = args
        app.launch()
        sleep(2)
        shot(app, "onboarding")
        let box = app.descendants(matching: .any)["acceptTerms"].firstMatch
        if box.waitForExistence(timeout: 6) {
            var tries = 0
            while !box.isHittable && tries < 6 { app.swipeUp(); tries += 1; shot(app, "onboarding-scroll\(tries)") }
            box.tap()
            let start = app.buttons.matching(NSPredicate(format: "label IN %@", ["Start", "Empezar", "C'est parti", "Commencer"])).firstMatch
            if start.exists { start.tap() } else { app.buttons.allElementsBoundByIndex.last?.tap() }
        }
        let accept = app.buttons["acceptDisclaimer"]
        if accept.waitForExistence(timeout: 2) { shot(app, "disclaimer"); accept.tap() }
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow While Using App"]
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        sleep(1)
        shot(app, "home-loading")

        let topSpot = app.buttons["topSpot"], row = app.buttons["spotRow"].firstMatch
        let noSpot = app.descendants(matching: .any)["noSpot"]
        let noGo = app.descendants(matching: .any)["noGoRow"].firstMatch
        let deadline = Date().addingTimeInterval(80)
        while !topSpot.exists && !row.exists && !noSpot.exists && !noGo.exists && Date() < deadline { _ = row.waitForExistence(timeout: 1) }
        sleep(3)
        shot(app, "results")
        for i in 1...5 { app.swipeUp(); sleep(1); shot(app, "results-scroll\(i)") }
        for _ in 0..<7 { app.swipeDown() }
        if env["REVIEW_SHORT"] == "1" { return }

        // Search options sheets
        for chip in ["startChip", "driveChip", "conditionsChip", "riderChip"] {
            let c = app.buttons[chip]
            guard c.exists && c.isHittable else { continue }
            c.tap(); sleep(2); shot(app, "chip-\(chip)")
            app.swipeUp(); sleep(1); shot(app, "chip-\(chip)-2")
            dismissSheet(app)
        }

        // Spot page
        if !topSpot.exists && !row.exists {
            let notK = app.buttons.containing(NSPredicate(format: "label CONTAINS '('")).firstMatch
            if notK.exists { notK.tap(); sleep(2); shot(app, "notkiteable"); app.swipeUp(); sleep(1); shot(app, "notkiteable-2") }
        }
        let target = topSpot.exists ? topSpot : (row.exists ? row : app.buttons["noGoRow"].firstMatch)
        if target.exists {
            target.tap(); sleep(4)
            shot(app, "spot")
            for i in 1...6 { app.swipeUp(); sleep(1); shot(app, "spot-scroll\(i)") }
            for _ in 0..<9 { app.swipeDown() }
            let hero = app.descendants(matching: .any)["spotMapHero"].firstMatch
            if hero.exists && hero.isHittable {
                hero.tap(); sleep(4); shot(app, "map")
                let close = app.buttons["spotMapClose"]
                if close.exists { close.tap() } else { dismissSheet(app) }
                sleep(1)
            }
            let info = app.buttons["scoreInfo"]
            if info.exists && info.isHittable { info.tap(); sleep(1); shot(app, "score-info"); app.swipeUp(); sleep(1); shot(app, "score-info-2"); dismissSheet(app) }
            app.navigationBars.buttons.firstMatch.tap()
            sleep(1)
        }

        // Every tab
        let tabs = app.tabBars.buttons
        let count = tabs.count
        for i in 1..<max(count, 1) {
            tabs.element(boundBy: i).tap(); sleep(2)
            shot(app, "tab\(i)")
            for s in 1...3 { app.swipeUp(); sleep(1); shot(app, "tab\(i)-scroll\(s)") }
            for _ in 0..<5 { app.swipeDown() }
        }
    }

    @MainActor
    private func dismissSheet(_ app: XCUIApplication) {
        for label in ["Done", "Listo", "OK", "Terminé", "OK"] where app.buttons[label].exists {
            app.buttons[label].firstMatch.tap(); sleep(1); return
        }
        app.swipeDown(velocity: .fast); app.swipeDown(velocity: .fast); sleep(1)
    }

    @MainActor
    private func shot(_ app: XCUIApplication, _ name: String) {
        n += 1
        let s = app.screenshot()
        let a = XCTAttachment(screenshot: s)
        a.name = name; a.lifetime = .keepAlways; add(a)
        if let dir = env["SHOTS_DIR"] {
            let tag = env["REVIEW_TAG"] ?? "run"
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            try? s.pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(String(format: "%@-%02d-%@.png", tag, n, name)))
        }
    }
}
