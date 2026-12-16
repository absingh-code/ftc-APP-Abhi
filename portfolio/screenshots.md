# Screenshot Gallery

The repository contains **17 real simulator captures** from the native 1.5 (10) build. They are not mockups or generated images. No UI screenshots exist in the upstream repositories for the September prototype or the October classic app, and the 2.0 source has not been built on this Windows host. The capture gaps are listed below so the portfolio does not overstate evidence.

## Provenance

| Property | Value |
|---|---|
| Source | `FTCTeamHub-simulator-results` CI artifact, run `47477616515` |
| Commit | `bc05ca7` ("Fix Practice Lab smoke test scrolling for expanded Hub") |
| Version | 1.5 (10) — not 2.0 |
| Device | iPhone 17 Pro simulator |
| OS | iOS 26.2 |
| Size | 1206 × 2622 PNG for all 17 images |
| Data | Seeded fixture workspace (`--ui-testing-workspace`) |
| Export | Attachments exported from `.xcresult`; names normalized to lowercase-hyphenated |
| Tests | `UITests/WorkspaceSmokeTests.swift` in the 1.5 source history |

The original capture index is in [`../docs/screenshots/README.md`](../docs/screenshots/README.md).

## Gallery

### Home, match day and watchlist

| Home (light) | Home with next match (dark) | Match Day Brief (dark) | Teams watchlist (dark) |
|---|---|---|---|
| ![Home light](../docs/screenshots/today-light.png) | ![Home dark](../docs/screenshots/home-dark.png) | ![Match Day Brief dark](../docs/screenshots/match-day-brief-dark.png) | ![Teams watchlist dark](../docs/screenshots/teams-watchlist-dark.png) |

### Scouting and competition

| Match Draft scouting (light) | Team 36611 profile (light) | Practice Lab results (dark) |
|---|---|---|
| ![Scouting light](../docs/screenshots/scouting-light.png) | ![Profile light](../docs/screenshots/profile-light.png) | ![Practice results dark](../docs/screenshots/practice-results-dark.png) |

### Engineering and team operations

| Robot Issue detail (dark) | Readiness run (dark) | Engineering Sprint (dark) | Tasks (light) |
|---|---|---|---|
| ![Robot issue dark](../docs/screenshots/robot-issue-dark.png) | ![Readiness dark](../docs/screenshots/readiness-dark.png) | ![Engineering Sprint dark](../docs/screenshots/engineering-sprint-dark.png) | ![Tasks light](../docs/screenshots/tasks-light.png) |

### Communication and settings

| Team Chat (dark) | Settings (light) |
|---|---|
| ![Chat dark](../docs/screenshots/chat-dark.png) | ![Settings light](../docs/screenshots/settings-light.png) |

### Sign-in and verification

| Sign-in (light) | Email sign-in (light) | Sign-in at Accessibility XXXL (dark) | Verify email error state (dark) |
|---|---|---|---|
| ![Sign-in light](../docs/screenshots/sign-in-light.png) | ![Email sign-in light](../docs/screenshots/email-sign-in-light.png) | ![Sign-in accessibility dark](../docs/screenshots/sign-in-accessibility-dark.png) | ![Email verification dark](../docs/screenshots/email-verification-dark.png) |

## What these captures prove

- The 1.5 native shell launches with a five-tab bar and coherent light/dark appearance.
- Home, Match Day Brief, scouting, team profile, chat, practice results, robot issues, readiness, engineering sprint, settings and tasks render real labels and fixture data.
- Email sign-in remains reachable at Accessibility XXXL.

## What they do not prove (and what must be fixed before release)

- **The iOS 26 floating tab bar covers a full row** (Robot & CAD on Home) and the row beneath it in some lists at rest.
- **The Accessibility XXXL sign-in screen hyphenates** "Compe-tition" and "Engi-neer-ing" and pushes the Google card below the fold. The UI test conditionally scrolls before asserting the email action, so it does not prove a clean large-text layout.
- The Home capture shows **"Match time unavailable"** because the fixture has no scheduled start; time/zone rendering is only code-verified.
- Only **one device size** is represented. Compact iPhone, iPad, landscape, VoiceOver and Reduce Motion are unverified.
- The captures show **1.5, not 2.0**. They do not show Operations, coordinator-only finance, any-team onboarding, the Console UI refresh, Sign in with Apple, account deletion or the privacy/support links.
- App Store screenshot sets must be recaptured from the signed 2.0 build at accepted iPhone and iPad sizes. These 1206 × 2622 internal captures are portfolio evidence only.

## Coverage matrix by era

| Era | Repository | Captures in repo | Notes |
|---|---|---|---|
| Sep 5–Oct 5, 2026 | `FTC-2026-2027` | None | Only app icon and launch storyboard exist. Run the prototype on macOS to capture if historical screenshots are required. |
| Sep 27, 2026 | HIG revamp branch | None | Source snapshot only. |
| Oct 10, 2026 | `app` | None | Source snapshot only. |
| Oct 9–Dec 4, 2026 | `FTCTeamHub` | 17 CI captures (1.5 build) | Shown above. |
| Dec 16, 2026 | TeamHub 2.0 source | None yet | Needs Xcode build + simulator/device capture on macOS. |

## Regenerate from source on macOS

```bash
FTCTEAMHUB_SIMULATOR_RUNTIME=iOS-26-2 bash scripts/test-ios.sh
xcrun xcresulttool export attachments --path build/test/FTCTeamHub.xcresult --output-path build/test/screenshots
```

For 2.0, capture at least the screens listed in `docs/app-store/app-store-listing.md` ("Screenshots plan") and update this gallery with the new commit ID and build number.
