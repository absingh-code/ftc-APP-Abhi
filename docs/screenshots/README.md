# Screenshots

These are real captures from the CI simulator UI-test run on the build commit, not mockups or generated images.

| Property | Value |
|---|---|
| Source | `FTCTeamHub-simulator-results` artifact, run 47477616515 |
| Device | iPhone 17 Pro simulator |
| OS | iOS 26.2 |
| Commit | `bc05ca7` |
| Data | Seeded fixture workspace (`--ui-testing-workspace`) |
| Format | PNG, exported from `.xcresult` attachments |
| Appearance | Per-test light or dark, as named |

The captures are curated from `WorkspaceSmokeTests`. They show the shipping UI at one device size. They are not physical-device captures and do not cover compact iPhone, iPad, landscape, VoiceOver, or every screen.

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
| [robot-issue-dark.png](robot-issue-dark.png) | Robot Issue detail, dark | `testReportAndResolveRobotIssue` |
| [readiness-dark.png](readiness-dark.png) | Completed readiness run, dark | `testCompleteReadinessRun` |
| [engineering-sprint-dark.png](engineering-sprint-dark.png) | Engineering Sprint, dark | `testEngineeringOperationsScreens` |
| [sign-in-light.png](sign-in-light.png) | Sign-in, light | `testLoginLayout` |
| [email-sign-in-light.png](email-sign-in-light.png) | Email sign-in fields, light | `testLoginLayout` |
| [sign-in-accessibility-dark.png](sign-in-accessibility-dark.png) | Sign-in at Accessibility XXXL, dark | `testSignInAtAccessibilityTextSize` |
| [email-verification-dark.png](email-verification-dark.png) | Verify-email screen after a failed check, dark | `testEmailVerificationScreenDoesNotCrash` |

## What the captures support

- The app launches into a coherent native shell with a five-tab bar.
- Home has a wide next-match surface, quick actions, and supporting tiles.
- Match Day Brief, scouting, chat, practice, issues, readiness, settings, and tasks render with real labels and data.
- Light and dark appearances both work; the accent stays blue in both.
- The email action remains reachable at Accessibility XXXL, but the layout is not clean: the Competition/Engineering row hyphenates mid-word (“Compe-tition”, “Engi-neer-ing”) and the Google card falls below the fold.

## What the captures show that needs work

- The iOS 26 floating tab bar covers a full row (Robot & CAD on Home) and the row beneath in some lists at rest.
- The Accessibility XXXL sign-in layout hyphenates the Competition/Engineering chips and pushes the Google card below the fold; the UI test conditionally scrolls before asserting the email action, so it does not prove a clean large-text layout.
- The only Home capture shows “Match time unavailable” because the fixture has no scheduled start; time/zone rendering is code-verified, not capture-verified.
- Only one device size is represented.

## Regenerate

```bash
FTCTEAMHUB_SIMULATOR_RUNTIME=iOS-26-2 bash scripts/test-ios.sh
xcrun xcresulttool export attachments --path build/test/FTCTeamHub.xcresult --output-path build/test/screenshots
```

The exported attachment names are test-defined (`Today-light`, `Home-dark`, etc.). Renaming to the lowercase hyphenated form in this folder is a packaging step, not a content change.
