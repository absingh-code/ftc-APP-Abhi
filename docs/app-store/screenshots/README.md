# App Store screenshots

These are the App Store Connect screenshot sets for Team Hub 2.0, captured from the real app on GitHub Actions simulators by `UITests/AppStoreScreenshotTests.swift` (workflow **App Store screenshots**, run [`51435711687`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51435711687) on commit `c3f9b09`). They are not mockups or generated images.

## Sets

| Folder | Simulator | OS | Pixel size | Files | App Store Connect slot |
|---|---|---|---|---|---|
| [`iphone/`](iphone/) | iPhone 17 Pro Max | iOS 26.5 | 1320 × 2868 | 10 | iPhone Dynamic Island (large display) — optional extra set |
| [`iphone-medium/`](iphone-medium/) | iPhone 17 Pro | iOS 26.5 | 1206 × 2622 | 10 | iPhone Dynamic Island (medium display) — **required** |
| [`ipad/`](ipad/) | iPad Pro 13-inch (M5) | iOS 26.5 | 2064 × 2752 | 10 | iPad 13-inch display — **required** while the app supports iPad |

Apple's current [screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications) list the iPhone Dynamic Island medium display and the iPad 13-inch display as required. The 6.9-inch large iPhone set is an optional extra set. Upload all 10 images of each set in filename order.

## Provenance

| Property | Value |
|---|---|
| Workflow run | [`51435711687`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51435711687) — attempt 1 was cancelled while queued (GitHub macOS capacity). Attempt 2 ran the iPhone 17 Pro Max job (passed); the queued medium iPhone and iPad jobs were cancelled after 15 minutes. Attempt 3 queued medium iPhone and iPad again and was cancelled. Attempt 4 ran the medium iPhone job (passed); the iPad job was cancelled while queued. Attempt 5 ran the iPad job (passed). The iPhone and medium iPhone successes were preserved across reruns. Final run conclusion: success. |
| Commit | `c3f9b09` |
| Version | 2.0 (11) simulator build |
| Toolchain | Xcode 26.6, iOS 26.5 simulator runtime |
| Test | `FTCTeamHubUITests/AppStoreScreenshotTests/testCaptureAppStoreScreenshots` — 1 test, 0 failures (285.933 s iPhone 17 Pro Max, 288.654 s iPhone 17 Pro, 177.074 s iPad Pro 13-inch) |
| Artifacts | `FTCTeamHub-app-store-screenshots-iphone` (2,221,508 bytes), `FTCTeamHub-app-store-screenshots-iphone-medium` (2,214,170 bytes), `FTCTeamHub-app-store-screenshots-ipad` (1,958,032 bytes) |
| Status bar | Overridden to 9:41, battery 100%, Wi-Fi and cellular bars |
| Data | Labeled fixture workspace (`--ui-testing-workspace`); Team Access uses `--ui-testing-membership`; the invite sheet uses `--ui-testing-workspace --ui-testing-invite`. No real student data. |
| Fixture match | Tomorrow at 16:30 America/New_York (Dec 24, 2026 in these captures), opponents #1234 Riverbots and #5678 Northside Nerds, with a scouting assignment for #1234 |

`scripts/capture-app-store-screenshots.sh` selected the simulators, booted them, set the status bar and ran the test. `scripts/export-xcresult-screenshots.py` renamed the attachments and rejected any PNG that did not match the accepted App Store size. All 30 PNGs were opened and reviewed before commit.

## Index (all three sets)

| File | Screen and what it shows |
|---|---|
| `01-home-dark.png` | Home in dark appearance: next match card (Qualification 12 at 4:30 PM EST, Red alliance), quick actions and Today tasks; iPad also shows the Operations summary (part shortages, next meeting) |
| `02-match-day-brief-dark.png` | Match Day Brief in dark appearance: scheduled match with opponents #36611, #1234 and #5678, scouting row for #1234 Riverbots, robot readiness and open tasks; iPad also shows Schedule Source (FTCScout and retrieved time) |
| `03-hub-dark.png` | Hub in dark appearance: workspace card with code and Administrator role, Invite a Teammate action, Operations, competition/build and team-tool rows |
| `04-invite-ready-dark.png` | Invite Teammate after Create Invitation: Invitation ready card, workspace code, Copy, Share Invitation and Done. On iPhone it is a full-height sheet; on iPad it is a centered form sheet over the dimmed Hub |
| `05-team-chat-dark.png` | Team Chat in dark appearance: three fixture messages from Morgan Lee and You |
| `06-scouting-light.png` | Match Draft scouting form in light appearance: Autonomous, TeleOp, End of TeleOp, Reliability & Penalties and Other Observations |
| `07-work-tasks-light.png` | Hub → Work → Tasks in light appearance: To Do and In Progress sections with the two fixture tasks; on iPad the Work screen shows the top tab bar instead of the bottom tab bar |
| `08-team-access-light.png` | Team Access in light appearance (Join a Team): signed-in fixture account, workspace code field, Accept Invitation, Check Team Access Again, and the Terms of Use / Privacy Policy footer |
| `09-sign-in-legal-light.png` | Sign-in in light appearance: Continue with Email, Sign in with Apple, Sign in with Google, "By continuing, you agree to our Terms of Use and Privacy Policy," and the private-workspace note |
| `10-settings-about-light.png` | Settings: Legal & Support (Privacy Policy, Terms of Use, Support / Contact Us, Report an App Issue), the 100% free note, and About Team Hub (Created by Aabheer Singh, Team FTC 36611 · Wild Circuits, "Made and created by Aabheer Singh · © 2026 Aabheer Singh. All rights reserved.") above Sign Out. iPad shows the full Settings page with the top tab bar; the iPhone sets are scrolled to these rows |

The sets use the same screen order on every device. On iPad, root screens (Home, Work, Settings) use the top tab bar, Team Access is a centered card, and Team Chat has fewer elements per row and more open space.

## Limits

- These are simulator captures from the 2.0 (11) build, not captures from the signed TestFlight build.
- On the iPhone sets, the scrolled Settings capture hides the top Personalization and Account rows, and the top `Version 2.0 (11)` row sits partly under the navigation bar; all Legal & Support rows, the About credit and Sign Out are fully visible.
- They cover these ten screens only. The splash, Appearance studio, Operations, finance, practice, readiness, Robot Issue and account deletion are not in the App Store sets.
- The 24 internal captures in [`../../screenshots/`](../../screenshots/) are separate iPhone 17 Pro (1206 × 2622, iOS 26.2) CI evidence and are not the submission sets.

## Regenerate

Run GitHub → **Actions** → **App Store screenshots** → **Run workflow**. Download the three artifacts, replace the PNGs in these folders (keep the filenames), review them, and update the run/commit rows above. Run `python3 scripts/static-audit.py` after replacing the files: it checks the 10 filenames and pixel sizes in every folder.
