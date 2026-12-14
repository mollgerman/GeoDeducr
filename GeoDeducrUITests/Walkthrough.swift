import XCTest

@MainActor final class Walkthrough: XCTestCase {
    let app = XCUIApplication()
    var n = 0

    @MainActor func shot(_ name: String) {
        n += 1
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = String(format: "%02d_%@", n, name)
        a.lifetime = .keepAlways
        add(a)
    }
    @MainActor func tapMap(_ x: Double, _ y: Double) {
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)).tap()
        sleep(1)
    }
    @MainActor @discardableResult func tap(_ label: String, _ wait: Double = 5) -> Bool {
        let b = app.buttons[label].firstMatch
        guard b.waitForExistence(timeout: wait), b.isHittable else { print("NOT TAPPABLE:", label); return false }
        b.tap(); return true
    }

    @MainActor func testWalk() {
        continueAfterFailure = true
        app.launch()
        shot("splash")
        XCTAssertTrue(app.buttons["Skip the tutorial"].waitForExistence(timeout: 15))
        sleep(1); shot("onboarding_video")
        for i in 1...3 { tap("Next"); sleep(1); shot("onboarding_rule\(i)") }
        XCTAssertTrue(tap("Let's play!"))
        sleep(2); shot("home")
        tap("Passport"); sleep(1); shot("passport_empty")
        tap("Settings"); sleep(1); shot("settings")
        app.swipeUp(); sleep(1); tap("Acknowledgements"); sleep(1); shot("acknowledgements")
        tap("Home"); sleep(1)

        // Classic: one round, every drawer state, pause
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Classic'")).firstMatch.tap()
        sleep(8); shot("classic_start")
        tap("Show all clues"); sleep(1); shot("drawer_open_1")
        for _ in 1...4 { app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Unlock next clue'")).firstMatch.tap(); sleep(1) }
        shot("drawer_open_5")
        let w = app.windows.firstMatch
        func drag(_ a: Double, _ b: Double) { w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: a)).press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: b))); sleep(1) }
        drag(0.70, 0.78); shot("drawer_scrolled_middle")
        drag(0.62, 0.90); drag(0.62, 0.90); shot("drawer_scrolled_top")
        tap("Minimize the clues"); sleep(1); shot("drawer_min")
        tapMap(0.5, 0.35); shot("pin")
        XCTAssertTrue(tap("Confirm guess")); sleep(4); shot("result")
        XCTAssertTrue(tap("Pause")); sleep(1); shot("pause")
        tap("Quit to Home"); sleep(1); shot("quit_confirm"); tap("Quit game"); sleep(2); shot("home_after_quit")

        // Daily: the whole game, then the card must be closed
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Daily'")).firstMatch.tap()
        sleep(4); shot("daily_start")
        for round in 1...5 {
            tapMap(0.5, 0.35)
            XCTAssertTrue(tap("Confirm guess")); sleep(3)
            shot("daily_result\(round)")
            XCTAssertTrue(tap(round == 5 ? "See results" : "Next round")); sleep(2)
        }
        shot("summary")
        XCTAssertFalse(app.buttons["Play again"].exists)
        let home = app.buttons.matching(identifier: "Home").allElementsBoundByIndex.last { $0.isHittable }
        home?.tap(); sleep(2); shot("home_daily_played")
        let today = NSPredicate(format: "label BEGINSWITH 'Today:'")
        XCTAssertTrue(app.descendants(matching: .any).matching(today).firstMatch.exists)
        XCTAssertFalse(app.buttons.matching(today).firstMatch.exists)
        tap("Passport"); sleep(1); shot("passport_after")
        tap("List"); sleep(1); shot("passport_list")
        tap("Settings"); sleep(1); shot("settings_top")
        app.swipeUp(); sleep(1); shot("settings_bottom")
    }
}

/// Runs after Walkthrough (classes run in name order): the main screens at the largest text size.
@MainActor final class ZLargestText: XCTestCase {
    let app = XCUIApplication()
    var n = 0

    @MainActor func shot(_ name: String) {
        n += 1
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = String(format: "ax%02d_%@", n, name)
        a.lifetime = .keepAlways
        add(a)
    }
    @MainActor @discardableResult func tap(_ label: String, _ wait: Double = 5) -> Bool {
        let b = app.buttons[label].firstMatch
        guard b.waitForExistence(timeout: wait), b.isHittable else { print("NOT TAPPABLE:", label); return false }
        b.tap(); return true
    }

    @MainActor func testScreens() {
        continueAfterFailure = true
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        sleep(4); shot("home")
        app.swipeUp(); sleep(1); shot("home_scrolled")
        tap("Passport"); sleep(1); shot("passport")
        tap("List"); sleep(1); shot("passport_list")
        tap("Settings"); sleep(1); shot("settings")
        app.swipeUp(); sleep(1); shot("settings_2")
        app.swipeUp(); sleep(1); shot("settings_3")
        tap("Home"); sleep(1)
        app.swipeDown(); sleep(1)
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Classic'")).firstMatch.tap()
        sleep(8); shot("classic_start")
        tap("Show all clues"); sleep(1); shot("drawer_open")
        tap("Minimize the clues"); sleep(1)
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap(); sleep(1)
        shot("pin")
        tap("Confirm guess"); sleep(4); shot("result")
        app.swipeUp(); sleep(1); shot("result_scrolled")
        tap("Pause"); sleep(1); shot("pause")
        tap("Quit to Home"); sleep(1); shot("quit_confirm"); tap("Quit game"); sleep(2)
        tap("Settings"); sleep(1)
        app.swipeUp(); sleep(1)
        tap("Replay tutorial"); sleep(2); shot("onboarding_video")
        for i in 1...3 { tap("Next"); sleep(1); shot("onboarding_rule\(i)") }
    }
}
