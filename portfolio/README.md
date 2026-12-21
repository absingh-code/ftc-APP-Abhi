# Engineering Portfolio Guide

This repository is the single structured home for the Team Hub engineering story: three original repositories, 229 upstream commits, 17 real 2.0 CI screenshots, 176 emulator tests and the current 2.0 SwiftUI app with a live shared backend. The runnable iOS app is at the repository root so it can be opened directly on macOS with XcodeGen.

| Read this | What it gives you |
|---|---|
| [timeline.md](timeline.md) | Chronological story from the first prototype to 2.0, with dates, commit IDs and screenshot coverage |
| [changelog.md](changelog.md) | Detailed explanation of every major change and addition, grouped by theme and era |
| [commit-history.md](commit-history.md) | Every commit from all three upstream repositories plus integration commits |
| [repositories.md](repositories.md) | Repository lineage, branch inventory, merge method and provenance |
| [screenshots.md](screenshots.md) | Gallery of the 17 real CI captures, provenance and honest capture gaps |
| [architecture.md](architecture.md) | 2.0 architecture, data flow, roles, finance boundary and offline model |
| [app-store.md](app-store.md) | App Store readiness summary and remaining blockers |
| [../archive/README.md](../archive/README.md) | Notes on the two archived repositories and preserved branches |
| [../docs/README.md](../docs/README.md) | Full technical documentation index for the app |
| [../docs/app-store/README.md](../docs/app-store/README.md) | Full App Review guideline audit and pre-submission checklist |
| [../docs/remaining-plan.md](../docs/remaining-plan.md) | Ranked plan for the remaining master-prompt domains |
| [../index.html](../index.html) | Self-contained visual portfolio page (for GitHub Pages or local browser) |

## Short version

- **September 5–October 5, 2026:** the early prototype in `FTC-wildcircuits/FTC-2026-2027` grows from a single SwiftUI app into a Firebase-synced team workspace with scouting, tasks, notebook, ideas, chat and an unsigned IPA workflow.
- **October 10, 2026:** `absingh-code/app` continues the classic app with Google sign-in, Firebase Auth, season event sync and a Gemini rulebook assistant (later superseded).
- **October 9–December 4, 2026:** `absingh-code/FTCTeamHub` builds the native SwiftUI revamp through Beta 7–10 and delivers the verified 1.5 (10) unsigned IPA with 17 CI screenshots.
- **December 15–16, 2026:** the 2.0 source adds Operations, coordinator-only finance privacy, any-team onboarding, account lifecycle/Apple sign-in work, 160 edge-case emulator tests (174 total), a Console UI refresh and App Store readiness files. All three repositories are merged here.
- **December 17, 2026:** the shared Firebase backend `wild-circuits-team-hub` goes live (Email/Password + Google, deployed rules and `records.data` index override, REST smoke test passed and cleaned up). CI run `50231836590` passes all four jobs with 19 unit + 2 native integration + 10 UI tests and builds two verified unsigned 2.0 (11) IPAs; commit `1db9702` fixes SwiftData resetting `updated` timestamps to 2001 across nine models, commit `c68c989` adds coordinator removal of reported chat messages and completes the `updatedAt` cleanup with an audit guard, and commits `2217e58`–`d814a6d` fix deleted-message removal, ship the live Firebase client config for zero-setup sign-in, and clear the iOS 26 tab bar. CI run `50231836590` confirms all four jobs pass.
- **December 20, 2026:** commit `bac18cc` hardens team creation and invite acceptance: clear connectivity and invite errors, role validation, no role downgrade for an active member, and opening the newly joined team. Real Auth emulator email/password tests cover create team, invite, join, unverified denial, revoke, re-invite and rejoin (162 edge cases; 176 total). The repository is renamed to `absingh-code/ftc-APP-Abhi` and all live links are updated; Privacy Policy, Support and issue URLs returned HTTP 200. CI run `50586177643` passes all four jobs with 20 unit + 2 native integration + 10 UI tests and two verified unsigned 2.0 (11) IPAs. The 17 screenshots remain from run `50231836590`.
- **Today:** 176/176 emulator tests, CI build/tests and static checks pass, and the live backend is smoke-tested. It is **not yet signed, device-tested or ready to submit** to the App Store; paid Apple Developer membership (Cider or paid), the Apple capability/provider, device/account tests, submission screenshots and App Store Connect remain. Checklist: `docs/app-store/README.md`.
