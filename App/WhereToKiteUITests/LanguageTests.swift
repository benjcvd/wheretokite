import XCTest

/// Me → Language: the pick sticks and the app opens in that language next time.
///
/// Xcode launches the app in the scheme's test language (English) every time, so a relaunch
/// can't show the Spanish screens here. The test checks that the pick survives a relaunch
/// instead; iOS applying the saved language at launch was checked by hand (WHE-233).
final class LanguageTests: XCTestCase {
    /// A saved profile and accepted terms: straight to the tabs, no onboarding.
    private static let profile = "<" + Data(#"{"weightKg":75,"kites":[9,12],"level":"intermediate"}"#.utf8)
        .map { String(format: "%02x", $0) }.joined() + ">"
    private static let base = ["-riderProfile", profile, "-disclaimerAccepted", "YES", "-searchOrigin", "41.3874,2.1686"]

    @MainActor
    func testPickSpanishThenBack() throws {
        let app = XCUIApplication()
        app.launchArguments = Self.base
        app.launch()
        let picker = openPicker(app)
        picker.tap()
        app.buttons["Español"].tap()
        XCTAssertTrue(app.alerts["Reopen WhereToKite"].waitForExistence(timeout: 3))
        app.alerts.buttons["OK"].tap()

        // Next launch: the pick is still there.
        app.terminate()
        app.launch()
        XCTAssertTrue(shows(openPicker(app), "Español"), "Spanish not kept after relaunch: \(picker.label) \(String(describing: picker.value))")

        // Back to the phone's language, so other tests run in English.
        picker.tap()
        app.buttons["Same as iPhone"].tap()
        app.terminate()
        app.launch()
        XCTAssertTrue(shows(openPicker(app), "Same as iPhone"), "still on Spanish after going back")
    }

    @MainActor private func openPicker(_ app: XCUIApplication) -> XCUIElement {
        XCTAssertTrue(app.tabBars.buttons["Me"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Me"].tap()
        let picker = app.buttons["languagePicker"]
        var tries = 0
        while !picker.isHittable && tries < 4 { app.swipeUp(); tries += 1 }
        return picker
    }

    @MainActor private func shows(_ picker: XCUIElement, _ text: String) -> Bool {
        picker.label.contains(text) || (picker.value as? String)?.contains(text) == true
    }
}
