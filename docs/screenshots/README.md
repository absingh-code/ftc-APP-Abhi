# Screenshots

> **Historical UI note (2026-12-21):** these 17 captures are real simulator output from run `50231836590` (commit `d814a6d`) and show the earlier 2.0 "Console" UI. The December 21 overhaul (new HubMark logo and app icon, stone/obsidian palettes, accent tokens, rebuilt sign-in, Team Access dual-mode flow, Home, Hub, invite sheet and Appearance studio) was made after these captures. It is compiled and tested in CI, but these images do not show it. Regenerate them on a Mac with `bash scripts/test-ios.sh` and a fresh capture pass before using them as visual evidence.

These are real captures from the CI simulator UI-test run on the 2.0 (11) build commit, not mockups or generated images.

| Property | Value |
|---|---|
| Source | `FTCTeamHub-simulator-results` artifact, run `50231836590` |
| Device | iPhone 17 Pro simulator |
| OS | iOS 26.2 |
| Commit | `d814a6d` |
| Version | 2.0 (11) unsigned CI build |
| Data | Seeded fixture workspace (`--ui-testing-workspace`) |
| Format | PNG, exported from `.xcresult` attachments |
| Appearance | Per-test light or dark, as named |

The captures are curated from `WorkspaceSmokeTests`. They show the 2.0 UI at one simulator size. They are not physical-device captures and do not cover compact iPhone, iPad, landscape, VoiceOver, signed-in live accounts, Operations or every screen.

## Index

| File | Screen | Test |
|---|---|---|
| [today-light.png](today-light.png) | Home, light | `testWorkspaceAndSettings` |
| [settings-light.png](settings-light.png) | Settings, light | `testWorkspaceAndSettings` |
| [tasks-light.png](tasks-light.png) | Hub → Work → Tasks, light | `testWorkspaceAndSettings` |
| [home-dark.png](home-dark.png) | Home with next-match hero, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [match-day-brief-dark.png](match-day-brief-dark.png) | Match Day Brief, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [teams-watchlist-dark.png](teams-watchlist-dark.png) | Teams watchlist after save/remove/undo, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [scouting-light.png](scouting-light.png) | Match Draft scouting form, light | `testCompetitionAndConversationLayouts` |
| [profile-light.png](profile-light.png) | Team 36611 profile, light | `testCompetitionAndConversationLayouts` |
| [chat-dark.png](chat-dark.png) | Team Chat, dark | `testCompetitionAndConversationLayouts` |
| [practice-results-dark.png](practice-results-dark.png) | Practice Lab results, dark | `testPracticeLabCountsCompletedTrials` |
| [robot-issue-dark.png](robot-issue-dark.png) | Robot Issue detail with correct updated timestamp and History above the tab bar, dark | `testReportAndResolveRobotIssue` |
| [readiness-dark.png](readiness-dark.png) | Completed readiness run, dark | `testCompleteReadinessRun` |
| [engineering-sprint-dark.png](engineering-sprint-dark.png) | Engineering Sprint, dark | `testEngineeringOperationsScreens` |
| [sign-in-light.png](sign-in-light.png) | Sign-in, light | `testLoginLayout` |
| [email-sign-in-light.png](email-sign-in-light.png) | Email sign-in fields, light | `testLoginLayout` |
| [sign-in-accessibility-dark.png](sign-in-accessibility-dark.png) | Sign-in at Accessibility XXXL, dark | `testSignInAtAccessibilityTextSize` |
| [email-verification-dark.png](email-verification-dark.png) | Verify-email screen after a failed check, dark | `testEmailVerificationScreenDoesNotCrash` |

## What the captures support

- Team Hub 2.0 launches into the five-tab shell with real labels and fixture data.
- Home shows the next-match surface, quick actions and Operations summary; Match Day Brief, watchlist, scouting, profile, chat, practice, robot issue, readiness, engineering sprint, settings and tasks render in light or dark appearance.
- **Accessibility XXXL sign-in is fixed:** the decorative chip row is hidden and Email Sign-In, Sign in with Apple and Sign in with Google are all visible without hyphenation.
- **SwiftData timestamps are fixed:** Robot Issue History shows `Reported` and `Last updated` on Dec 18, 2026 at 5:40 AM instead of Jan 1, 2001.
- **iOS 26 bottom tab-bar clearance is added:** Home, Hub and Robot Issue get bottom content space, and Robot Issue has a keyboard Done button. The capture shows History above the floating tab bar with the keyboard dismissed. The Home capture is at the top of scroll, so it still shows content behind the glass bar; confirm Home and Hub on device.

## What the captures show that still needs work

- **Only one device size is represented** (iPhone 17 Pro simulator); iPad, compact iPhone, landscape, VoiceOver, Reduce Motion and physical-device captures are missing.
- **Home shows “Time pending”** because the fixture match has no scheduled start; time/zone rendering is code-verified, not capture-verified.
- These are internal captures of the unsigned 2.0 CI build. They do not prove working Sign in with Apple (needs the paid capability), live-account flows, Operations or Create Team. App Store screenshot sets must be captured from the signed build at accepted iPhone and iPad sizes.

## Regenerate

```bash
FTCTEAMHUB_SIMULATOR_RUNTIME=iOS-26-2 bash scripts/test-ios.sh
xcrun xcresulttool export attachments --path build/test/FTCTeamHub.xcresult --output-path build/test/screenshots
```

The exported attachment names are test-defined (`Today-light`, `Home-dark`, etc.). Renaming to the lowercase hyphenated form in this folder is a packaging step, not a content change.
