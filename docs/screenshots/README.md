# Screenshots

> **UI note (2026-12-21):** these 17 captures were refreshed from CI run `50727267493` on commit `1f13ce7`, the final audit-hardening commit of the December 21 overhaul. They show the redesign — the `HubMark` logo, stone and obsidian surfaces, Signal Orange accent, rebuilt sign-in with the vector Google button, and focus-first Home — together with the refreshed Settings, verify-email, readiness, Robot Issue, scouting, chat, sprint, practice and watchlist screens. Hub, Team Access (Join/Create), the invite sheet and the Appearance studio are not among these 17 captures yet.

These are real captures from the CI simulator UI-test run on the 2.0 (11) build commit, not mockups or generated images.

| Property | Value |
|---|---|
| Source | `FTCTeamHub-simulator-results` artifact, run `50727267493` |
| Device | iPhone 17 Pro simulator |
| OS | iOS 26.2 |
| Commit | `1f13ce7` |
| Version | 2.0 (11) unsigned CI build |
| Data | Seeded fixture workspace (`--ui-testing-workspace`) |
| Format | PNG, exported from `.xcresult` attachments (1206 × 2622) |
| Appearance | Per-test light or dark, as named |

The captures are curated from `WorkspaceSmokeTests`. They show the 2.0 UI at one simulator size. They are not physical-device captures and do not cover compact iPhone, iPad, landscape, VoiceOver, signed-in live accounts, Hub, Team Access, the invite sheet, the Appearance studio or every screen.

## Index

| File | Screen | Test |
|---|---|---|
| [today-light.png](today-light.png) | Home, light: masthead, next-match hero, quick actions, Today | `testWorkspaceAndSettings` |
| [settings-light.png](settings-light.png) | Settings, light: Appearance entry, current style, Privacy, Support, issue link | `testWorkspaceAndSettings` |
| [tasks-light.png](tasks-light.png) | Hub → Work → Tasks, light | `testWorkspaceAndSettings` |
| [home-dark.png](home-dark.png) | Home with next-match hero, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [match-day-brief-dark.png](match-day-brief-dark.png) | Match Day Brief, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [teams-watchlist-dark.png](teams-watchlist-dark.png) | Teams watchlist after save/remove/undo, dark | `testOpenBriefAndUndoWatchlistRemoval` |
| [scouting-light.png](scouting-light.png) | Match Draft scouting form, light | `testCompetitionAndConversationLayouts` |
| [profile-light.png](profile-light.png) | Team 36611 profile, light | `testCompetitionAndConversationLayouts` |
| [chat-dark.png](chat-dark.png) | Team Chat, dark | `testCompetitionAndConversationLayouts` |
| [practice-results-dark.png](practice-results-dark.png) | Practice Lab results, dark | `testPracticeLabCountsCompletedTrials` |
| [robot-issue-dark.png](robot-issue-dark.png) | Resolved Robot Issue detail with History above the tab bar, dark | `testReportAndResolveRobotIssue` |
| [readiness-dark.png](readiness-dark.png) | Completed readiness run, dark | `testCompleteReadinessRun` |
| [engineering-sprint-dark.png](engineering-sprint-dark.png) | Engineering Sprint, dark | `testEngineeringOperationsScreens` |
| [sign-in-light.png](sign-in-light.png) | Sign-in, light: HubMark, Team Hub hero, Email, Apple, Google | `testLoginLayout` |
| [email-sign-in-light.png](email-sign-in-light.png) | Email sign-in sheet, light | `testLoginLayout` |
| [sign-in-accessibility-dark.png](sign-in-accessibility-dark.png) | Sign-in at Accessibility XXXL, dark | `testSignInAtAccessibilityTextSize` |
| [email-verification-dark.png](email-verification-dark.png) | Verify-email screen after a failed check, dark | `testEmailVerificationScreenDoesNotCrash` |

## What the captures support

- Team Hub 2.0 launches into the five-tab shell with real labels and fixture data.
- The redesign is visible across screens: the `HubMark` mark in the Home masthead and sign-in header, matte stone (`#F4F4F5` / white cards) and obsidian (`#0A0A0C` / `#141416` cards) surfaces, 1px hairlines, Signal Orange primary actions and links, and tabular figures.
- Home leads with the next-match hero and a single "Open Match" action, then three quick actions, Today items, and the rest below. Settings shows the Appearance entry and current style. Hub keeps its `HubArea` destinations for Work and Pit, so Home deep links still land on them.
- **Accessibility XXXL sign-in holds:** the mark, eyebrow, "Team Hub" hero, description and primary button stack without clipping; the page scrolls to the remaining providers.
- **SwiftData timestamps are fixed:** Robot Issue History shows `Reported` and `Last updated` on Dec 21, 2026 at 3:29 AM instead of Jan 1, 2001.
- **iOS 26 bottom tab-bar clearance is added:** Robot Issue shows History above the floating tab bar with the keyboard dismissed. Home and Match Day Brief are captured at the top of scroll and still show content behind the glass bar; confirm on device.

## What the captures show that still needs work

- **Only one device size is represented** (iPhone 17 Pro simulator); iPad, compact iPhone, landscape, VoiceOver, Reduce Motion and physical-device captures are missing.
- **Not captured yet:** Hub masthead and invite sheet, Team Access (Join/Create), the Appearance studio and Cobalt/Emerald/Obsidian accents, Operations, coordinator finance, account deletion and live sign-in screens.
- **Home shows "Time pending"** because the fixture match has no scheduled start; time/zone rendering is code-verified, not capture-verified.
- These are internal captures of the unsigned 2.0 CI build. They do not prove working Sign in with Apple (needs the paid capability), live-account flows or Create Team. App Store screenshot sets must be captured from the signed build at accepted iPhone and iPad sizes.

## Regenerate

```bash
FTCTEAMHUB_SIMULATOR_RUNTIME=iOS-26-2 bash scripts/test-ios.sh
xcrun xcresulttool export attachments --path build/test/FTCTeamHub.xcresult --output-path build/test/screenshots
```

The exported attachment names are test-defined (`Today-light`, `Home-dark`, etc.). Renaming to the lowercase hyphenated form in this folder is a packaging step, not a content change.
