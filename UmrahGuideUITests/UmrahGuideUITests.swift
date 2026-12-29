import XCTest

final class UmrahGuideUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func scrollToAndTap(_ element: XCUIElement, in app: XCUIApplication, maxSwipes: Int = 5) {
        if element.waitForExistence(timeout: 3) && element.isHittable {
            element.tap()
            return
        }
        for _ in 0..<maxSwipes {
            app.swipeUp()
            if element.exists && element.isHittable {
                element.tap()
                return
            }
        }
        XCTAssertTrue(element.exists, "Element not found after scrolling: \(element)")
        element.tap()
    }

    func testFullGuidedWorkflowTawafYemeniStopOnCompleteAndSai() throws {
        let app = XCUIApplication()
        app.launchEnvironment["UMRAH_RESET_ON_LAUNCH"] = "1"
        app.launch()

        // 0. First screen is Mode Selector (Tawaf Only vs Complete Umrah)
        XCTAssertTrue(app.buttons["select_tawaf_only_button"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["select_complete_umrah_button"].exists)

        // 0b. Enter standalone Tawaf Only mode -> starts on Step 1 of 2 (Prepare & Begin Tawaf)
        app.buttons["select_tawaf_only_button"].tap()
        XCTAssertTrue(app.staticTexts["TAWAF ONLY"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Prepare & Begin Tawaf"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Tawaf Intention (Niyyah)"].waitForExistence(timeout: 4))
        app.buttons["tawaf_only_next_rounds_button"].tap()

        // Step 2 of 2: Tawaf 7 Circuits -> ends cleanly at Tawaf
        XCTAssertTrue(app.staticTexts["Round 1 of 7"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["next_step_button"].exists)
        for _ in 1...7 {
            scrollToAndTap(app.buttons["complete_tawaf_round_button"], in: app)
        }
        XCTAssertTrue(app.buttons["finish_tawaf_only_button"].waitForExistence(timeout: 5))
        app.buttons["finish_tawaf_only_button"].tap()

        // Back on Mode Selector! Now select Complete Umrah
        XCTAssertTrue(app.buttons["select_complete_umrah_button"].waitForExistence(timeout: 5))
        app.buttons["select_complete_umrah_button"].tap()

        // 1. Step 1 renders cleanly
        XCTAssertTrue(app.staticTexts["Step 1 of 12"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Preparation & Personal Hygiene"].exists)

        // 2. Navigate Steps 1 -> 2 -> 3
        app.buttons["next_step_button"].tap()
        XCTAssertTrue(app.staticTexts["Step 2 of 12"].waitForExistence(timeout: 4))
        app.buttons["next_step_button"].tap()
        XCTAssertTrue(app.staticTexts["Step 3 of 12"].waitForExistence(timeout: 4))

        // 3. Open Checklist sheet and jump to Step 8 (Tawaf)
        app.buttons["open_checklist_button"].tap()
        scrollToAndTap(app.buttons["checklist_step_8"], in: app)

        // 4. Verify Tawaf starts on Round 1, Compass Rounds pill exists, and Rabbana atina is NOT shown yet
        XCTAssertTrue(app.staticTexts["Round 1 of 7"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["toggle_compass_rounds_button"].waitForExistence(timeout: 4))
        XCTAssertFalse(app.staticTexts["Between Rukn al-Yamani & Hajar al-Aswad"].exists)

        // 5. Mark Yemeni Corner -> dismiss iOS notification permission dialog if prompted -> Rabbana atina + quick button appear
        scrollToAndTap(app.buttons["mark_yemeni_corner_button"], in: app)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allowBtn = springboard.alerts.buttons["Allow"]
        if allowBtn.waitForExistence(timeout: 3) {
            allowBtn.tap()
        }
        XCTAssertTrue(app.staticTexts["Yemeni Corner — Recite Rabbana atina"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Between Rukn al-Yamani & Hajar al-Aswad"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["quick_complete_tawaf_round_button"].waitForExistence(timeout: 4))

        // 6. Tap quick Reached Black Stone button -> Round advances to 2 AND Yemeni Corner dua immediately disappears!
        app.buttons["quick_complete_tawaf_round_button"].tap()
        XCTAssertTrue(app.staticTexts["Round 2 of 7"].waitForExistence(timeout: 4))
        XCTAssertFalse(app.staticTexts["Between Rukn al-Yamani & Hajar al-Aswad"].exists)

        // 6b. Open Extra Supplications from Tawaf, verify Fortress of the Muslim duas & category filtering
        scrollToAndTap(app.buttons["tawaf_supplications_button"], in: app)
        XCTAssertTrue(app.staticTexts["Forgiveness & Complete Well-Being"].waitForExistence(timeout: 4))
        app.buttons["Forgiveness"].tap()
        XCTAssertTrue(app.staticTexts["Sayyidul Istighfar (Master Supplication for Forgiveness)"].waitForExistence(timeout: 4))
        app.buttons["Family"].tap()
        XCTAssertTrue(app.staticTexts["Mercy for Parents"].waitForExistence(timeout: 4))
        app.buttons["close_supplications_button"].tap()

        // 7. Jump to Step 11 (Sa'i) and verify Safa -> Marwa -> Safa transition
        app.buttons["open_checklist_button"].tap()
        scrollToAndTap(app.buttons["checklist_step_11"], in: app)

        XCTAssertTrue(app.staticTexts["Lap 1 of 7"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Safa → Marwa"].exists)
        scrollToAndTap(app.buttons["complete_sai_lap_button"], in: app)
        XCTAssertTrue(app.staticTexts["Lap 2 of 7"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Marwa → Safa"].exists)

        // 8. Open Settings sheet, verify Ihram Rules tab, and reset cleanly
        app.buttons["open_settings_button"].tap()
        let ihramTab = app.buttons["Ihram Rules"]
        XCTAssertTrue(ihramTab.waitForExistence(timeout: 4))
        ihramTab.tap()
        XCTAssertTrue(app.staticTexts["Prohibitions While in Ihram"].waitForExistence(timeout: 4))
        app.buttons["Settings"].tap()
        scrollToAndTap(app.buttons["reset_umrah_button"], in: app)
        XCTAssertTrue(app.staticTexts["Step 1 of 12"].waitForExistence(timeout: 5))
    }
}
