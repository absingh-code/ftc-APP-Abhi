# App Store screenshots

These are the App Store Connect screenshot sets for Team Hub 2.0, captured from the real app on GitHub Actions simulators by `UITests/AppStoreScreenshotTests.swift` (workflow **App Store screenshots**, run [`51369198643`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51369198643) on commit `69a2e42`). They are not mockups or generated images.

## Sets

| Folder | Simulator | OS | Pixel size | Files | App Store Connect slot |
|---|---|---|---|---|---|
| [`iphone/`](iphone/) | iPhone 17 Pro Max | iOS 26.5 | 1320 × 2868 | 8 | iPhone Dynamic Island (large display) — optional extra set |
| [`iphone-medium/`](iphone-medium/) | iPhone 17 Pro | iOS 26.5 | 1206 × 2622 | 8 | iPhone Dynamic Island (medium display) — **required** |
| [`ipad/`](ipad/) | iPad Pro 13-inch (M5) | iOS 26.5 | 2064 × 2752 | 8 | iPad 13-inch display — **required** while the app supports iPad |

Apple's current [screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications) list the iPhone Dynamic Island medium display and the iPad 13-inch display as required. The 6.9-inch large iPhone set is an optional extra set. Upload all 8 images of each set in filename order.

## Provenance

| Property | Value |
|---|---|
| Workflow run | [`51369198643`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51369198643) — attempt 1 captured both iPhone sets; the iPad job was cancelled while queued (GitHub macOS capacity) and passed in attempt 2. Final run conclusion: success. |
| Commit | `69a2e42` |
| Version | 2.0 (11) simulator build |
| Toolchain | Xcode 26.6, iOS 26.5 simulator runtime |
| Test | `FTCTeamHubUITests/AppStoreScreenshotTests/testCaptureAppStoreScreenshots` — 1 test, 0 failures (119.6 s iPhone large, 159.0 s iPhone medium, 173.6 s iPad) |
| Artifacts | `FTCTeamHub-app-store-screenshots-iphone`, `FTCTeamHub-app-store-screenshots-iphone-medium`, `FTCTeamHub-app-store-screenshots-ipad` |
| Status bar | Overridden to 9:41, battery 100%, Wi-Fi and cellular bars |
| Data | Labeled fixture workspace (`--ui-testing-workspace`); Team Access uses `--ui-testing-membership`; the invite sheet uses `--ui-testing-workspace --ui-testing-invite`. No real student data. |
| Fixture match | Tomorrow at 16:30 America/New_York (Dec 24, 2026 in these captures), opponents #1234 Riverbots and #5678 Northside Nerds, with a scouting assignment for #1234 |

`scripts/capture-app-store-screenshots.sh` selected the simulators, booted them, set the status bar and ran the test. `scripts/export-xcresult-screenshots.py` renamed the attachments and rejected any PNG that did not match the accepted App Store size. All 24 PNGs were opened and reviewed before commit.

## Index (all three sets)

| File | Screen and what it shows |
|---|---|
| `01-home-dark.png` | Home in dark appearance: next match card (Qualification 12 at 4:30 PM EST, Red alliance), quick actions, Today tasks, Operations summary |
| `02-match-day-brief-dark.png` | Match Day Brief in dark appearance: scheduled match with opponents #36611, #1234 and #5678, scouting row for #1234 Riverbots, robot readiness, open tasks, schedule source |
| `03-hub-dark.png` | Hub in dark appearance: workspace card with code and Administrator role, Invite a Teammate action, Operations, competition/build and team-tool rows |
| `04-invite-ready-dark.png` | Invite Teammate after Create Invitation: Invitation ready card, workspace code, Copy, Share Invitation and Done. On iPhone it is a full-height sheet; on iPad it is a centered form sheet over the dimmed Hub |
| `05-team-chat-dark.png` | Team Chat in dark appearance: three fixture messages from Morgan Lee and You |
| `06-scouting-light.png` | Match Draft scouting form in light appearance: Autonomous, TeleOp, End of TeleOp, Reliability & Penalties and Other Observations |
| `07-work-tasks-light.png` | Hub → Work → Tasks in light appearance: To Do and In Progress sections with the two fixture tasks; the iPad capture shows the full Hub list instead of the bottom tab bar |
| `08-team-access-light.png` | Team Access in light appearance (Join a Team): signed-in fixture account, workspace code field, Accept Invitation and Check Team Access Again |

The sets use the same screen order on every device. The iPad captures show the top tab bar and iPad layouts; Team Chat has fewer elements per row and more open space on iPad.

## Limits

- These are simulator captures from the 2.0 (11) build, not captures from the signed TestFlight build.
- They cover these eight screens only. The splash, sign-in, Settings, Appearance studio, Operations, finance, practice, readiness, Robot Issue and account deletion are not in the App Store sets.
- The 24 internal captures in [`../../screenshots/`](../../screenshots/) are separate iPhone 17 Pro (1206 × 2622, iOS 26.2) CI evidence and are not the submission sets.

## Regenerate

Run GitHub → **Actions** → **App Store screenshots** → **Run workflow**. Download the three artifacts, replace the PNGs in these folders (keep the filenames), review them, and update the run/commit rows above. Run `python3 scripts/static-audit.py` after replacing the files: it checks the 8 filenames and pixel sizes in every folder.
