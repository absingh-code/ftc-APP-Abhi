import XCTest

final class WorkspaceSmokeTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testWorkspaceAndSettings() {
        let app = launchWorkspace(appearance: "Light")
        capture("Today-light", from: app)
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Appearance"].exists)
        capture("Settings-light", from: app)
        app.tabBars.buttons["Hub"].tap()
        tapRow("Work", in: app)
        XCTAssertTrue(app.staticTexts["Pack the spare controller"].waitForExistence(timeout: 10))
        capture("Tasks-light", from: app)
    }

    @MainActor
    func testLaunchSplash() {
        // `--ui-testing-splash` holds the splash still for eight seconds and
        // renders the orb at rest, so the launch art can be captured without
        // relying on simulator timing.
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-splash", "--ui-testing-login", "-appearance", "Dark"]
        app.launch()
        capture("Launch-splash-dark", from: app)
    }

    @MainActor
    func testEmailVerificationScreenDoesNotCrash() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-verification", "-appearance", "Dark"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Verify your email"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["I’ve Verified My Email"].exists)
        XCTAssertTrue(app.buttons["Send Verification Link"].exists)
        app.buttons["I’ve Verified My Email"].tap()
        XCTAssertTrue(app.staticTexts["Verification is still pending. Open the latest email link and check again."].waitForExistence(timeout: 5))
        capture("Email-verification-dark", from: app)
    }

    @MainActor
    func testEngineeringOperationsScreens() {
        let app = launchWorkspace(appearance: "Dark")
        app.tabBars.buttons["Hub"].tap()
        tapRow("Engineering Sprint", in: app)
        XCTAssertTrue(app.navigationBars["Engineering Sprint"].waitForExistence(timeout: 8))
        capture("Engineering-sprint-dark", from: app)
    }

    @MainActor
    func testLoginLayout() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-login", "-appearance", "Light"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Team Hub"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Continue with Email"].exists)
        capture("Sign-in-light", from: app)
        app.buttons["Continue with Email"].tap()
        XCTAssertTrue(app.textFields["Email address"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.secureTextFields["Password"].exists)
        capture("Email-sign-in-light", from: app)
    }

    @MainActor
    func testSignInAtAccessibilityTextSize() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-login", "-appearance", "Dark",
                               "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Team Hub"].waitForExistence(timeout: 10))
        let email = app.buttons["Continue with Email"]
        if !email.isHittable { app.swipeUp() }
        XCTAssertTrue(email.isHittable)
        capture("Sign-in-accessibility-dark", from: app)
    }

    @MainActor
    func testOpenBriefAndUndoWatchlistRemoval() {
        let app = launchWorkspace(appearance: "Dark")
        let nextMatch = app.buttons["Open Match"]
        XCTAssertTrue(nextMatch.waitForExistence(timeout: 8))
        capture("Home-dark", from: app)
        nextMatch.tap()
        XCTAssertTrue(app.navigationBars["Match Day Brief"].waitForExistence(timeout: 8))
        capture("Match-day-brief-dark", from: app)
        app.tabBars.buttons["Teams"].tap()
        let save = app.buttons["Save team 36611"]
        XCTAssertTrue(save.waitForExistence(timeout: 8))
        save.tap()
        let remove = app.buttons["Remove saved team 36611"]
        XCTAssertTrue(remove.waitForExistence(timeout: 8))
        remove.tap()
        app.buttons["Undo"].tap()
        XCTAssertTrue(remove.waitForExistence(timeout: 8))
        capture("Teams-watchlist-dark", from: app)
    }

    @MainActor
    func testPracticeLabCountsCompletedTrials() {
        let app = launchWorkspace(appearance: "Dark")
        app.tabBars.buttons["Hub"].tap()
        let practice = app.staticTexts["Practice Lab"]
        for _ in 0..<6 {
            if practice.exists && practice.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(practice.waitForExistence(timeout: 8))
        XCTAssertTrue(practice.isHittable)
        practice.tap()
        app.buttons["New Practice Session"].tap()
        let title = "Autonomous repeatability"
        let objective = app.textFields["Test objective"]
        XCTAssertTrue(objective.waitForExistence(timeout: 8))
        objective.tap()
        objective.typeText(title)
        let revision = app.textFields["Robot revision"]
        revision.tap()
        revision.typeText("Rev B")
        app.navigationBars.buttons["Save"].tap()
        let session = app.staticTexts[title]
        XCTAssertTrue(session.waitForExistence(timeout: 8))
        session.tap()
        for title in ["Record Success", "Record Miss", "Record Incomplete"] {
            let attempt = app.buttons[title]
            for _ in 0..<3 where !attempt.isHittable { app.swipeUp() }
            XCTAssertTrue(attempt.isHittable)
            attempt.tap()
        }
        let summary = app.staticTexts["Successful trials, 1 of 2"]
        for _ in 0..<3 where !summary.isHittable { app.swipeDown() }
        XCTAssertTrue(summary.waitForExistence(timeout: 8))
        capture("Practice-results-dark", from: app)
    }

    @MainActor
    func testCompetitionAndConversationLayouts() {
        let layouts = [
            ("chat", "Team Chat", "Dark"),
            ("profile", "Team 36611", "Light"),
            ("scouting", "Match Draft", "Light")
        ]
        for (screen, title, appearance) in layouts {
            let app = XCUIApplication()
            app.launchArguments = ["--ui-testing-workspace", "--screen=" + screen, "-appearance", appearance]
            app.launch()
            XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 15))
            capture(screen + "-" + appearance.lowercased(), from: app)
            app.terminate()
        }
    }

    @MainActor
    func testReportAndResolveRobotIssue() {
        let app = launchWorkspace(appearance: "Dark")
        let quickIssue = app.buttons["Report a Robot Issue"]
        for _ in 0..<3 where !quickIssue.isHittable { app.swipeUp() }
        quickIssue.tap()
        XCTAssertTrue(app.navigationBars["New Robot Issue"].waitForExistence(timeout: 8))
        let title = "Check connector " + String(UUID().uuidString.prefix(4))
        let titleField = app.textFields["Title"]
        XCTAssertTrue(titleField.exists)
        titleField.tap()
        titleField.typeText(title)
        app.navigationBars.buttons["Save"].tap()
        XCTAssertTrue(app.navigationBars["Home"].waitForExistence(timeout: 8))

        app.tabBars.buttons["Hub"].tap()
        tapRow("Pit", in: app)
        tapRow("Robot Issues", in: app)
        let saved = app.staticTexts[title]
        XCTAssertTrue(saved.waitForExistence(timeout: 8))
        saved.tap()
        XCTAssertTrue(app.navigationBars["Robot Issue"].waitForExistence(timeout: 8))
        let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Status")).firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 8))
        picker.tap()
        let resolved = app.buttons["Resolved"]
        XCTAssertTrue(resolved.waitForExistence(timeout: 8))
        resolved.tap()
        let note = app.textFields["What fixed it?"].exists ? app.textFields["What fixed it?"] : app.textViews["What fixed it?"]
        XCTAssertTrue(note.waitForExistence(timeout: 8))
        note.tap()
        note.typeText("Reseated the connector.")
        let done = app.toolbars.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5), "Robot Issue keyboard must offer Done")
        done.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 5), "Done must dismiss the keyboard")

        let window = app.windows.firstMatch
        let tabBar = app.tabBars.firstMatch
        let lastUpdated = app.staticTexts["Last updated"]
        XCTAssertTrue(lastUpdated.waitForExistence(timeout: 5))
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        var updatedFrame = lastUpdated.frame
        for _ in 0..<6 {
            updatedFrame = lastUpdated.frame
            if updatedFrame.height > 0, updatedFrame.minY >= window.frame.minY,
               updatedFrame.maxY <= tabBar.frame.minY - 8 { break }
            app.swipeUp()
        }
        updatedFrame = lastUpdated.frame
        XCTAssertTrue(updatedFrame.height > 0 && updatedFrame.minY >= window.frame.minY &&
                      updatedFrame.maxY <= tabBar.frame.minY - 8,
                      "History must be on screen above the floating tab bar: updated \(updatedFrame), tab bar \(tabBar.frame), window \(window.frame)")
        capture("Robot-issue-dark", from: app)
        app.navigationBars.buttons["Save"].tap()
        XCTAssertTrue(app.navigationBars["Robot Issues"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.staticTexts[title].exists)
    }

    @MainActor
    func testCompleteReadinessRun() {
        let app = launchWorkspace(appearance: "Dark")
        app.tabBars.buttons["Hub"].tap()
        tapRow("Pit", in: app)
        tapRow("Readiness Checklists", in: app)
        XCTAssertTrue(app.navigationBars["Readiness"].waitForExistence(timeout: 8))
        app.buttons["Pre-match"].tap()

        let items = ["Secure a charged battery", "Check connectors and fasteners", "Confirm starting configuration",
                     "Select the planned autonomous routine", "Verify controllers and Driver Station"]
        for item in items {
            let button = app.buttons[item]
            XCTAssertTrue(button.waitForExistence(timeout: 8))
            if button.value as? String != "Checked" { button.tap() }
        }
        let complete = app.buttons["Complete Run"]
        if !complete.isHittable { app.swipeUp() }
        XCTAssertTrue(complete.isEnabled)
        complete.tap()
        XCTAssertTrue(app.staticTexts["Completed by"].waitForExistence(timeout: 8))
        capture("Readiness-dark", from: app)
    }

    @MainActor
    func testHubAndInviteSheet() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-workspace", "--ui-testing-invite", "-appearance", "Dark"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Home"].waitForExistence(timeout: 10))
        app.tabBars.buttons["Hub"].tap()
        XCTAssertTrue(app.navigationBars["Hub"].waitForExistence(timeout: 8))
        let inviteButton = app.buttons["Invite a Teammate"]
        XCTAssertTrue(inviteButton.waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Wild Circuits"].exists)
        capture("Hub-dark", from: app)
        inviteButton.tap()
        XCTAssertTrue(app.navigationBars["Invite Teammate"].waitForExistence(timeout: 8))
        capture("Invite-teammate-dark", from: app)
        let email = app.textFields["Teammate’s email address"]
        XCTAssertTrue(email.waitForExistence(timeout: 8))
        email.tap()
        email.typeText("jordan@example.invalid")
        let create = app.buttons["Create Invitation"]
        for _ in 0..<4 where !create.isHittable { app.swipeUp() }
        XCTAssertTrue(create.isHittable)
        XCTAssertTrue(create.isEnabled)
        create.tap()
        XCTAssertTrue(app.staticTexts["Invitation ready"].waitForExistence(timeout: 8))
        capture("Invite-ready-dark", from: app)
    }

    @MainActor
    func testTeamAccessJoinAndCreate() {
        let access = XCUIApplication()
        access.launchArguments = ["--ui-testing-membership", "-appearance", "Light"]
        access.launch()
        XCTAssertTrue(access.navigationBars["Team Access"].waitForExistence(timeout: 10))
        XCTAssertTrue(access.staticTexts["Start with your team."].waitForExistence(timeout: 8))
        capture("Team-access-join-light", from: access)
        let createMode = access.buttons["Create a Team"]
        XCTAssertTrue(createMode.waitForExistence(timeout: 8))
        createMode.tap()
        XCTAssertTrue(access.textFields["Team name"].waitForExistence(timeout: 8))
        XCTAssertTrue(createMode.isSelected)
        capture("Team-access-create-light", from: access)
    }

    @MainActor
    func testAppearanceStudio() {
        let studio = launchWorkspace(appearance: "Light")
        studio.buttons["Settings"].tap()
        XCTAssertTrue(studio.navigationBars["Settings"].waitForExistence(timeout: 8))
        tapRow("Appearance", in: studio)
        XCTAssertTrue(studio.navigationBars["Appearance"].waitForExistence(timeout: 8))
        let preview = studio.descendants(matching: .any)["studio-preview"]
        XCTAssertTrue(preview.waitForExistence(timeout: 8))
        let cobalt = studio.buttons["Cobalt"]
        XCTAssertTrue(cobalt.waitForExistence(timeout: 8))
        for _ in 0..<3 where !cobalt.isHittable { studio.swipeUp() }
        XCTAssertTrue(cobalt.isHittable)
        cobalt.tap()
        XCTAssertTrue(cobalt.isSelected)
        let clock = studio.buttons["24-hour"]
        for _ in 0..<5 where !clock.isHittable { studio.swipeUp() }
        XCTAssertTrue(clock.isHittable)
        clock.tap()
        XCTAssertTrue(clock.isSelected)
        // Scroll the Clock section clear of the floating tab bar while keeping
        // the Cobalt swatch on screen, then capture.
        let bar = studio.tabBars.firstMatch
        let clockDetail = studio.staticTexts["Used by the next-match clock and match day brief."]
        for _ in 0..<6 {
            let clearOfBar = !bar.exists || clock.frame.maxY <= bar.frame.minY - 12
            if clock.isHittable, clearOfBar, clockDetail.exists, clockDetail.isHittable, cobalt.isHittable { break }
            let start = studio.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
            let end = studio.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            start.press(forDuration: 0.05, thenDragTo: end)
        }
        XCTAssertTrue(clock.isHittable)
        XCTAssertTrue(clock.isSelected)
        XCTAssertTrue(cobalt.isHittable)
        XCTAssertTrue(cobalt.isSelected)
        XCTAssertTrue(bar.exists, "The floating tab bar must be visible")
        XCTAssertLessThanOrEqual(clock.frame.maxY, bar.frame.minY, "The Clock control must sit above the floating tab bar")
        capture("Appearance-cobalt-light", from: studio)
    }

    @MainActor
    private func launchWorkspace(appearance: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-workspace", "-appearance", appearance]
        app.launch()
        XCTAssertTrue(app.navigationBars["Home"].waitForExistence(timeout: 10))
        return app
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
