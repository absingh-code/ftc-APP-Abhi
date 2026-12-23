# Screenshots

> **UI note (2026-12-23):** these 24 captures were refreshed from CI run `51236013009` on commit `07595fb`. They show the "Obsidian & Titanium" pass: the full-bleed obsidian launch splash with a small centered frosted-glass orb and no text (`launch-splash-dark.png`), the slimmer `HubMark`, cooler alabaster/obsidian surfaces, monochrome Obsidian as the default accent on every default screen, and the existing rebuilt flows (sign-in, focus-first Home, Hub with the invite action, the invite sheet before and after Create Invitation is tapped, Team Access Join and Create in light mode, and the Appearance studio with the Cobalt accent and the Clock control and selected 24-hour pill above the floating tab bar), together with the refreshed Settings, verify-email, scouting, chat, sprint, practice, readiness, Robot Issue and watchlist screens.

These are real captures from the CI simulator UI-test run on the 2.0 (11) build commit, not mockups or generated images.

| Property | Value |
|---|---|
| Source | `FTCTeamHub-simulator-results` artifact, run `51236013009` |
| Device | iPhone 17 Pro simulator |
| OS | iOS 26.2 |
| Commit | `07595fb` |
| Version | 2.0 (11) unsigned CI build |
| Data | Seeded fixture workspace (`--ui-testing-workspace`); Team Access uses `--ui-testing-membership`; the invite sheet uses `--ui-testing-workspace --ui-testing-invite`; the splash capture uses `--ui-testing-splash --ui-testing-login` |
| Format | PNG, exported from `.xcresult` attachments (1206 × 2622) |
| Appearance | Per-test light or dark, as named |

The captures are curated from `WorkspaceSmokeTests` (14 UI tests). They show the 2.0 UI at one simulator size. They are not physical-device captures and do not cover compact iPhone, iPad, landscape, VoiceOver, signed-in live accounts, the dark Appearance studio, the Signal or Emerald accents, other surface modes, Operations, coordinator finance, account deletion, live sign-in or every screen.

## Index

| File | Screen | Test |
|---|---|---|
| [launch-splash-dark.png](launch-splash-dark.png) | Launch splash, dark: full-bleed obsidian field, small frosted-glass orb centered, soft halo, no text (held still by the `--ui-testing-splash` fixture) | `testLaunchSplash` |
| [today-light.png](today-light.png) | Home, light: masthead, next-match hero, quick actions, Today, monochrome Obsidian accent | `testWorkspaceAndSettings` |
| [settings-light.png](settings-light.png) | Settings, light: Appearance entry, current style "Light · Obsidian", Privacy, Support, issue link | `testWorkspaceAndSettings` |
| [hub-dark.png](hub-dark.png) | Hub, dark: administrator masthead with slim mark, one Invite a Teammate action, Operations and Competition & build rows (fixture workspace) | `testHubAndInviteSheet` |
| [invite-teammate-dark.png](invite-teammate-dark.png) | Invite Teammate sheet, dark: email field, role pill, Create Invitation disabled until the email is valid | `testHubAndInviteSheet` |
| [invite-ready-dark.png](invite-ready-dark.png) | Invite Teammate sheet after tapping Create Invitation, dark: Invitation ready card, workspace code, Copy, Share Invitation, Done | `testHubAndInviteSheet` |
| [appearance-cobalt-light.png](appearance-cobalt-light.png) | Appearance studio, light: Cobalt accent and 24-hour pill selected; the Clock control and its detail line sit above the floating tab bar, and the live preview reads 14:30 in Cobalt | `testAppearanceStudio` |
| [tasks-light.png](tasks-light.png) | Hub → Work → Tasks, light | `testWorkspaceAndSettings` |
| [home-dark.png](home-dark.png) | Home with next-match hero and monochrome Obsidian accent, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [match-day-brief-dark.png](match-day-brief-dark.png) | Match Day Brief, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [teams-watchlist-dark.png](teams-watchlist-dark.png) | Teams watchlist after save/remove/undo, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [scouting-light.png](scouting-light.png) | Match Draft scouting form, light | `testCompetitionAndConversationLayouts` |
| [profile-light.png](profile-light.png) | Team 36611 profile, light | `testCompetitionAndConversationLayouts` |
| [chat-dark.png](chat-dark.png) | Team Chat, dark | `testCompetitionAndConversationLayouts` |
| [practice-results-dark.png](practice-results-dark.png) | Practice Lab results, dark | `testPracticeLabCountsCompletedTrials` |
| [robot-issue-dark.png](robot-issue-dark.png) | Resolved Robot Issue detail with History above the tab bar, dark | `testReportAndResolveRobotIssue` |
| [readiness-dark.png](readiness-dark.png) | Completed readiness run, dark | `testCompleteReadinessRun` |
| [engineering-sprint-dark.png](engineering-sprint-dark.png) | Engineering Sprint, dark | `testEngineeringOperationsScreens` |
| [sign-in-light.png](sign-in-light.png) | Sign-in, light: slim HubMark, Team Hub hero, black monochrome Email and Apple actions, Google below | `testLoginLayout` |
| [email-sign-in-light.png](email-sign-in-light.png) | Email sign-in sheet, light | `testLoginLayout` |
| [sign-in-accessibility-dark.png](sign-in-accessibility-dark.png) | Sign-in at Accessibility XXXL, dark | `testSignInAtAccessibilityTextSize` |
| [email-verification-dark.png](email-verification-dark.png) | Verify-email screen after a failed check, dark | `testEmailVerificationScreenDoesNotCrash` |
| [team-access-join-light.png](team-access-join-light.png) | Team Access, light: Join a Team selected, workspace code field, Accept Invitation disabled | `testTeamAccessJoinAndCreate` |
| [team-access-create-light.png](team-access-create-light.png) | Team Access, light: Create a Team selected, team name, number and workspace code fields | `testTeamAccessJoinAndCreate` |

## What the captures support

- **Launch is fixed:** the native launch screen is only the obsidian `LaunchBackground` color (no stretched image), and `launch-splash-dark.png` shows the SwiftUI splash orb at rest with no text. The orb is drawn in code; its highlight, rim light and halo are visible against the obsidian field.
- **New brand and palette are visible:** the slimmer `HubMark` appears in the Home masthead tile, Hub masthead, sign-in header, invite-ready card and studio preview. Default screens use the monochrome Obsidian accent: white primary buttons and white selected states on dark, black primary buttons and black tab selection on light, over cool obsidian (`#07070A` canvas, `#111114` cards) and alabaster (`#F5F5F7` canvas, white cards) surfaces with 1px hairlines. Settings shows "Light · Obsidian".
- **The studio still re-themes live:** with Cobalt selected, the live preview and selected swatch switch to Cobalt blue, and the preview clock reads 14:30 on the 24-hour setting. The surface detail now reads "Alabaster canvas, white cards and obsidian ink." The test scrolls the studio until the Clock control sits 12 points above the floating tab bar, so the capture shows the Cobalt swatch, the Clock control, its selected 24-hour pill and the detail line all above the bar.
- **Hub, invite sheet and Team Access render as designed:** the administrator fixture shows the Hub masthead and one Invite a Teammate action; the sheet shows the email field, role pill and a Create Invitation button in the matte disabled style until the email is valid, then the Invitation ready card with the workspace code, Copy, Share Invitation and Done and no overlapping banner. Team Access shows Join a Team and Create a Team as distinct segments; its disabled Accept Invitation button uses the matte raised style, not the accent fill.
- **Fixture limits in these captures:** the Hub capture runs on the fixture workspace without a live `SharedWorkspace`, so the Communication, Membership, Finance and Procurement rows and the sync pill are absent, and the workspace code reads `fixture`. The invite sheet's send closure is a fixture no-op, so the Invitation ready card proves the success layout and state, not a Firestore write; unit and emulator tests cover the real invite write.
- **Accessibility XXXL sign-in holds:** with the shorter hero line, the mark, eyebrow, "Team Hub" hero, description, Continue with Email and Apple button stack without clipping; the page scrolls to the remaining provider.
- **SwiftData timestamps are fixed:** Robot Issue History shows `Reported` and `Last updated` on Dec 23, 2026 instead of Jan 1, 2001.
- **iOS 26 bottom tab-bar clearance is added:** Robot Issue shows History above the floating tab bar with the keyboard dismissed, and the Appearance studio capture shows the Clock control above the bar. Home and Match Day Brief are captured at the top of scroll and still show content behind the glass bar; confirm on device.

## What the captures show that still needs work

- **Only one device size is represented** (iPhone 17 Pro simulator); iPad, compact iPhone, landscape, VoiceOver, Reduce Motion and physical-device captures are missing.
- **Not captured yet:** the native launch screen or the splash transition in motion, the dark Appearance studio, the System surface mode, the Signal and Emerald accents, Operations, coordinator finance, account deletion, live sign-in, the invite-link flow and a filled Create form.
- **Home shows "Time pending"** because the fixture match has no scheduled start; time/zone rendering is code-verified, not capture-verified.
- These are internal captures of the unsigned 2.0 CI build. They do not prove working Sign in with Apple (needs the paid capability), live-account flows or Create Team. App Store screenshot sets must be captured from the signed build at accepted iPhone and iPad sizes.

## Regenerate

```bash
FTCTEAMHUB_SIMULATOR_RUNTIME=iOS-26-2 bash scripts/test-ios.sh
xcrun xcresulttool export attachments --path build/test/FTCTeamHub.xcresult --output-path build/test/screenshots
```

The exported attachment names are test-defined (`Today-light`, `Launch-splash-dark`, etc.). Renaming to the lowercase hyphenated form in this folder is a packaging step, not a content change.
