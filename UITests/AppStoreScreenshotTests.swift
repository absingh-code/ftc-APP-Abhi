import XCTest

/// Captures clean, fixture-backed product screens for the App Store listing.
/// The capture script runs this test on an iPhone 17 Pro Max (6.9-inch), an
/// iPhone 17 Pro (6.3-inch) and an iPad Pro 13-inch simulator so every image
/// matches an accepted App Store Connect size. Ten screens per device is the
/// App Store Connect maximum.
final class AppStoreScreenshotTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCaptureAppStoreScreenshots() {
        captureHomeAndBrief()
        captureHubAndInvite()
        captureChat()
        captureScouting()
        captureTasks()
        captureTeamAccess()
        captureLegalSignIn()
        captureSettingsAndAbout()
    }

    @MainActor
    private func captureHomeAndBrief() {
        let app = launch(["--ui-testing-workspace", "-appearance", "Dark"], navigation: "Home")
        let openMatch = app.buttons["Open Match"]
        XCTAssertTrue(openMatch.waitForExistence(timeout: 10))
        capture("01-home-dark", from: app)
        openMatch.tap()
        XCTAssertTrue(app.navigationBars["Match Day Brief"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Scouting"].waitForExistence(timeout: 8))
        capture("02-match-day-brief-dark", from: app)
        app.terminate()
    }

    @MainActor
    private func captureHubAndInvite() {
        let app = launch(["--ui-testing-workspace", "--ui-testing-invite", "-appearance", "Dark"],
                         navigation: "Home")
        tapTab("Hub", in: app)
        XCTAssertTrue(app.navigationBars["Hub"].waitForExistence(timeout: 10))
        let invite = app.buttons["Invite a Teammate"]
        XCTAssertTrue(invite.waitForExistence(timeout: 10))
        capture("03-hub-dark", from: app)
        invite.tap()
        XCTAssertTrue(app.navigationBars["Invite Teammate"].waitForExistence(timeout: 10))
        let email = app.textFields["Teammate’s email address"]
        XCTAssertTrue(email.waitForExistence(timeout: 8))
        email.tap()
        email.typeText("jordan@example.invalid")
        let create = app.buttons["Create Invitation"]
        for _ in 0..<5 where !create.isHittable { app.swipeUp() }
        XCTAssertTrue(create.isHittable)
        XCTAssertTrue(create.isEnabled)
        create.tap()
        XCTAssertTrue(app.staticTexts["Invitation ready"].waitForExistence(timeout: 8))
        capture("04-invite-ready-dark", from: app)
        app.terminate()
    }

    @MainActor
    private func captureChat() {
        let app = launch(["--ui-testing-workspace", "--screen=chat", "-appearance", "Dark"],
                         navigation: "Team Chat")
        let message = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Queue opens in ten minutes")).firstMatch
        XCTAssertTrue(message.waitForExistence(timeout: 8))
        capture("05-team-chat-dark", from: app)
        app.terminate()
    }

    @MainActor
    private func captureScouting() {
        let app = launch(["--ui-testing-workspace", "--screen=scouting", "-appearance", "Light"],
                         navigation: "Match Draft")
        XCTAssertTrue(app.staticTexts["Autonomous"].waitForExistence(timeout: 8))
        capture("06-scouting-light", from: app)
        app.terminate()
    }

    @MainActor
    private func captureTasks() {
        let app = launch(["--ui-testing-workspace", "-appearance", "Light"], navigation: "Home")
        tapTab("Hub", in: app)
        XCTAssertTrue(app.navigationBars["Hub"].waitForExistence(timeout: 10))
        tapRow("Work", in: app)
        XCTAssertTrue(app.staticTexts["Pack the spare controller"].waitForExistence(timeout: 10))
        capture("07-work-tasks-light", from: app)
        app.terminate()
    }

    @MainActor
    private func captureTeamAccess() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-membership", "-appearance", "Light"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Team Access"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.staticTexts["Start with your team."].waitForExistence(timeout: 8))
        capture("08-team-access-light", from: app)
        app.terminate()
    }

    @MainActor
    private func captureLegalSignIn() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-login", "-appearance", "Light"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Team Hub"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["Continue with Email"].waitForExistence(timeout: 10))
        let terms = app.buttons["legal-terms-link"]
        let privacy = app.buttons["legal-privacy-link"]
        for _ in 0..<5 where !(terms.exists && terms.isHittable && privacy.exists && privacy.isHittable) {
            app.swipeUp()
        }
        XCTAssertTrue(terms.exists && terms.isHittable, "Terms of Use link must be visible")
        XCTAssertTrue(privacy.exists && privacy.isHittable, "Privacy Policy link must be visible")
        capture("09-sign-in-legal-light", from: app)
        app.terminate()
    }

    @MainActor
    private func captureSettingsAndAbout() {
        let app = launch(["--ui-testing-workspace", "-appearance", "Light"], navigation: "Home")
        let settings = app.buttons["Settings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
        let privacy = app.buttons["settings-privacy-policy"].firstMatch
        let terms = app.buttons["settings-terms"].firstMatch
        let support = app.buttons["settings-support"].firstMatch
        let about = app.buttons["settings-about"].firstMatch
        let credit = app.descendants(matching: .any)["settings-credit"].firstMatch
        XCTAssertTrue(privacy.waitForExistence(timeout: 10))
        // Short drags keep enough of the list on screen to show the Legal &
        // Support rows and the About credit together. Full-page swipes can
        // jump past that window on the shorter iPhone display.
        for _ in 0..<16 {
            if privacy.isHittable, terms.isHittable, support.isHittable,
               about.exists, about.isHittable, credit.exists, credit.isHittable { break }
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.64))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.54))
            start.press(forDuration: 0.05, thenDragTo: end)
        }
        XCTAssertTrue(privacy.exists && privacy.isHittable, "Privacy Policy row must be visible")
        XCTAssertTrue(terms.exists && terms.isHittable, "Terms of Use row must be visible")
        XCTAssertTrue(support.exists && support.isHittable, "Support row must be visible")
        XCTAssertTrue(about.exists && about.isHittable, "About Team Hub row must be visible")
        XCTAssertTrue(credit.exists && credit.isHittable, "Creator credit must be visible")
        capture("10-settings-about-light", from: app)
        app.terminate()
    }

    @MainActor
    private func launch(_ arguments: [String], navigation: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        XCTAssertTrue(app.navigationBars[navigation].waitForExistence(timeout: 15),
                      "Missing navigation bar: \(navigation)")
        return app
    }

    @MainActor
    private func tapTab(_ label: String, in app: XCUIApplication) {
        let barButton = app.tabBars.buttons[label]
        if barButton.waitForExistence(timeout: 5) {
            barButton.tap()
            return
        }
        let button = app.buttons[label].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5), "Missing tab: \(label)")
        button.tap()
    }

    @MainActor
    private func tapRow(_ label: String, in app: XCUIApplication) {
        let button = app.buttons[label]
        let text = app.staticTexts[label]
        for _ in 0..<8 {
            if (button.exists && button.isHittable) || (text.exists && text.isHittable) { break }
            app.swipeUp()
        }
        if button.exists && button.isHittable {
            button.tap()
        } else if text.exists && text.isHittable {
            text.tap()
        } else {
            XCTFail("Missing or unreachable row: \(label)")
        }
    }

    @MainActor
    private func capture(_ name: String, from app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
