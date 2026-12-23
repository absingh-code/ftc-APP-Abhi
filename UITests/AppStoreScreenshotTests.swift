import XCTest

/// Captures clean, fixture-backed product screens for the App Store listing.
/// The capture script runs this test on an iPhone 17 Pro Max (6.9-inch) and an
/// iPad Pro 13-inch simulator so every image matches an accepted App Store
/// Connect size.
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
