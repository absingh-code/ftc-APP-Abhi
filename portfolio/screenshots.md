# Screenshot Gallery

The repository contains **17 real simulator captures** from the Team Hub 2.0 (11) CI build. They are not mockups or generated images. No UI screenshots exist in the upstream repositories for the September prototype or the October classic app, and no iPad, compact iPhone, landscape, VoiceOver, physical-device or signed-build App Store screenshot set exists yet.

## Provenance

| Property | Value |
|---|---|
| Source | `FTCTeamHub-simulator-results` CI artifact, run `50231836590` |
| Commit | `d814a6d` ("test: check Robot Issue History frame above tab bar") |
| Version | 2.0 (11), unsigned CI build |
| Device | iPhone 17 Pro simulator |
| OS | iOS 26.2 |
| Size | 1206 × 2622 PNG for all 17 images |
| Data | Seeded fixture workspace (`--ui-testing-workspace`) |
| Export | Attachments exported from `.xcresult`; names normalized to lowercase-hyphenated |
| Tests | `UITests/WorkspaceSmokeTests.swift` |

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

- Team Hub 2.0 launches with the five-tab shell and renders light/dark screens with real labels and fixture data.
- Home, Match Day Brief, watchlist, scouting, team profile, chat, practice results, robot issue, readiness, engineering sprint, settings and tasks screens are shown.
- **Accessibility XXXL sign-in is fixed:** the decorative chip row is hidden and Email Sign-In, Sign in with Apple and Sign in with Google are all visible without hyphenation.
- **SwiftData timestamps are fixed:** Robot Issue History shows the real updated timestamp on Dec 18, 2026 at 5:40 AM instead of Jan 1, 2001.
- **iOS 26 bottom tab-bar clearance is added:** Home, Hub and Robot Issue get bottom content space, and the Robot Issue capture shows History above the floating tab bar with the keyboard dismissed. The Home capture is at the top of scroll, so it still shows content behind the glass bar; confirm Home and Hub on device.

## What they do not prove (and what must be fixed before release)

- **One device size only.** iPad, compact iPhone, landscape, VoiceOver, Reduce Motion and physical-device captures are missing.
- The Home fixture shows **“Time pending”** because it has no scheduled match time; time/zone rendering is only code-verified.
- These are internal captures of the **unsigned** 2.0 CI build. They do not prove working Sign in with Apple (needs the paid capability), live-account flows, Operations or Create Team. App Store screenshot sets must be captured from the signed build at accepted iPhone and iPad sizes.

## Coverage matrix by era

| Era | Repository | Captures in repo | Notes |
|---|---|---|---|
| Sep 5–Oct 5, 2026 | `FTC-2026-2027` | None | Only app icon and launch storyboard exist. Run the prototype on macOS to capture if historical screenshots are required. |
| Sep 27, 2026 | HIG revamp branch | None | Source snapshot only. |
| Oct 10, 2026 | `app` | None | Source snapshot only. |
| Oct 9–Dec 4, 2026 | `FTCTeamHub` | 1.5 CI captures superseded by the 2.0 run | CI run `47477616515` built the verified unsigned 1.5 (10) IPAs; `release/` keeps those archives and logs. |
| Dec 15–17, 2026 | Team Hub 2.0 | 17 CI captures (run `50231836590`, commit `d814a6d`) | Shown above. No iPad, device or App Store sets yet. |

## Regenerate from source on macOS

```bash
FTCTEAMHUB_SIMULATOR_RUNTIME=iOS-26-2 bash scripts/test-ios.sh
xcrun xcresulttool export attachments --path build/test/FTCTeamHub.xcresult --output-path build/test/screenshots
```

For submission, capture at least the screens listed in `docs/app-store/app-store-listing.md` ("Screenshots plan") from the signed build on accepted iPhone and iPad sizes, then update this gallery with the new commit ID and build number.
