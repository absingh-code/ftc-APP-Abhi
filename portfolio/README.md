# Engineering Portfolio Guide

This repository is the single structured home for the Team Hub engineering story: three original repositories, 229 upstream commits, 17 real CI screenshots, 174 emulator tests and the current 2.0 source tree. The runnable iOS app is at the repository root so it can be opened directly on macOS with XcodeGen.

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
- **Today:** the 2.0 source passes 174/174 emulator tests and static checks. It is **not yet built, signed, device-tested or ready to submit** to the App Store; the macOS checklist is in `docs/app-store/README.md`.
