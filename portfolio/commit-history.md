# Complete Commit History Ledger

Every commit reachable in the merged repository, grouped by upstream repository stream. The three upstream repositories were merged with subtree merges. Native and prototype commit IDs are unchanged; the classic app stream was rewritten to replace a leaked Gemini API key with `REDACTED_GEMINI_API_KEY`, so its commit IDs from the redacted commit onward differ from upstream. Dates are author dates in `YYYY-MM-DD` and subjects are preserved verbatim. Portfolio documentation commits are not listed in the tables; inspect them with `git log --oneline --first-parent`.

## 1. FTC-2026-2027 prototype — main line (2026-09-05 → 2026-09-12, 122 commits)

| Date | Commit | Subject |
|---|---|---|
| 2026-09-05 | `9cd210f` | Create build-ipa.yml |
| 2026-09-05 | `508d27f` | Implement app entry point with dependency injection |
| 2026-09-05 | `f53f23c` | Create Models.swift |
| 2026-09-05 | `32a38af` | Create FTCScoutAPIClient.swift |
| 2026-09-05 | `c927acb` | Add backend services for auth and sync |
| 2026-09-05 | `b1b01e8` | Implement ScoutingTabView with MVVM architecture |
| 2026-09-05 | `5a863fe` | Create TasksTabView.swift |
| 2026-09-05 | `2ba753e` | Create NotebookTabView.swift |
| 2026-09-05 | `74385d9` | Add IdeasTabView with upvote and comment features |
| 2026-09-05 | `44e1f71` | Implement ActivityTabView for activity log display |
| 2026-09-05 | `a91d425` | Add files via upload |
| 2026-09-05 | `8eb75fd` | Add GitHub Actions workflow to build unsigned IPA |
| 2026-09-05 | `7d89c84` | Add files via upload |
| 2026-09-05 | `cf2398d` | Delete FTCTeamHub/project (1).yml |
| 2026-09-05 | `15a8756` | Delete build-ipa.yml |
| 2026-09-05 | `b7377ff` | Delete FTCTeamHub/SETUP_AND_DEPLOYMENT_GUIDE.pdf |
| 2026-09-05 | `dcf467a` | Add files via upload |
| 2026-09-05 | `34f6763` | Add files via upload |
| 2026-09-05 | `1c9b87f` | Delete FTCTeamHub/workflows directory |
| 2026-09-05 | `a699478` | Add files via upload |
| 2026-09-05 | `1cd2439` | Delete build-unsigned-ipa.yml |
| 2026-09-05 | `2881d51` | Add workflow to build unsigned .ipa for FTCTeamHub |
| 2026-09-05 | `0a99924` | Rename project (1).yml to project.yml |
| 2026-09-05 | `9e98ed3` | Modify build-unsigned-ipa.yml to auto-select Xcode version |
| 2026-09-05 | `7ac7b94` | Update NotebookTabView.swift |
| 2026-09-06 | `8d64378` | Delete FTCTeamHub/Models/Models.swift |
| 2026-09-06 | `11d0f41` | Add SwiftData models for FTC Team Management |
| 2026-09-06 | `7433fd8` | Create TrackedTeam model for FTC team bookmarking |
| 2026-09-06 | `2870fc0` | Implement KeychainService for user session persistence |
| 2026-09-06 | `d2c5055` | Add AuthenticationManager for user authentication |
| 2026-09-06 | `44c3b2c` | Delete FTCTeamHub/Services/FTCScoutAPIClient.swift |
| 2026-09-06 | `0eab342` | Create FTCScoutAPIClient.swift |
| 2026-09-06 | `c62c17f` | Delete FTCTeamHub/Services/BackendServices.swift |
| 2026-09-06 | `840a6c3` | Refactor app entry point and authentication flow |
| 2026-09-06 | `598147c` | Add files via upload |
| 2026-09-06 | `2a5d923` | Add files via upload |
| 2026-09-06 | `f00b914` | Add files via upload |
| 2026-09-06 | `83e4458` | Delete FTCTeamHub/Views/TasksTabView.swift |
| 2026-09-06 | `780236a` | Create TasksTabView.swift |
| 2026-09-06 | `af95c8d` | Delete FTCTeamHub/Views/NotebookTabView.swift |
| 2026-09-06 | `2a3b775` | Add NotebookTabView for managing notebook entries |
| 2026-09-06 | `e0e824d` | Delete FTCTeamHub/Views/IdeasTabView.swift |
| 2026-09-06 | `6a80dd1` | Add IdeasTabView with upvote and comment features |
| 2026-09-06 | `dc2a88a` | Create LiveDataTabView.swift |
| 2026-09-06 | `5ae4a91` | Delete FTCTeamHub/Views/ScoutingTabView.swift |
| 2026-09-06 | `fa0b0ea` | Delete FTCTeamHub/Views/ActivityTabView.swift |
| 2026-09-06 | `d5458eb` | Create PreviewSupport.swift |
| 2026-09-06 | `89a797a` | Delete FTCTeamHub/Services/FTCScoutAPIClient.swift |
| 2026-09-06 | `cd4649d` | Create FTCScoutAPIClient.swift |
| 2026-09-06 | `785c5b4` | Add files via upload |
| 2026-09-06 | `ee983ae` | Delete FTCTeamHub/Views/LiveDataTabView.swift |
| 2026-09-06 | `793f4b0` | Add LiveDataTabView for FTC data display |
| 2026-09-06 | `15ad641` | Delete project.yml |
| 2026-09-06 | `8a694c4` | Create project.yml |
| 2026-09-06 | `cfd9963` | Add files via upload |
| 2026-09-06 | `fffe8f1` | Configure Firebase and add sync service to app |
| 2026-09-06 | `fe4d9cc` | Add files via upload |
| 2026-09-06 | `477fd1c` | Add files via upload |
| 2026-09-06 | `df13c58` | Update FirebaseSyncService.swift |
| 2026-09-06 | `e4713bf` | Change syncService to lazy initialization |
| 2026-09-06 | `232aef0` | Update build-unsigned-ipa.yml |
| 2026-09-06 | `a221c16` | Update FTCTeamHubApp.swift |
| 2026-09-06 | `c0a64d1` | Update FirebaseSyncService.swift |
| 2026-09-06 | `7d4c7a1` | Enhance AuthenticationManager with Firestore sync |
| 2026-09-06 | `b8156e2` | Update AuthenticationManager.swift |
| 2026-09-06 | `0d4e778` | Update FTCTeamHubApp.swift |
| 2026-09-06 | `5d5ccf0` | Implement syncService for task updates and creation |
| 2026-09-06 | `f2c13f2` | Enable syncing of notebook entries and improve PDF export |
| 2026-09-06 | `f5e8b15` | Update IdeasTabView.swift |
| 2026-09-06 | `5fad0d8` | Integrate syncService for test run logging |
| 2026-09-11 | `68fdffb` | Add files via upload |
| 2026-09-11 | `413331b` | Add batteryLabel to TestRunRecord and clean up comments |
| 2026-09-11 | `c20e0fa` | Add files via upload |
| 2026-09-11 | `ba84bd7` | Add files via upload |
| 2026-09-11 | `a5b9c4b` | Add files via upload |
| 2026-09-11 | `030ce31` | Implement sync for Battery, ChecklistRun, and InventoryItem |
| 2026-09-11 | `dbe921f` | Enhance app with new features and services |
| 2026-09-11 | `f82f5e0` | Enhance preview support with new models and data |
| 2026-09-11 | `a33fe1e` | Update TestingTabView.swift |
| 2026-09-12 | `660f07e` | Update ChatService.swift |
| 2026-09-12 | `5e9542e` | Add files via upload |
| 2026-09-12 | `249246b` | Add files via upload |
| 2026-09-12 | `14153e4` | Add files via upload |
| 2026-09-12 | `eb1b591` | Update project.yml |
| 2026-09-12 | `f82b1a0` | Update PitOpsTabView.swift |
| 2026-09-12 | `30de837` | Update TasksTabView.swift |
| 2026-09-12 | `d24b547` | Add files via upload |
| 2026-09-12 | `067e766` | Add files via upload |
| 2026-09-12 | `9f70f1c` | Add files via upload |
| 2026-09-12 | `cdc2603` | Add Scoring Sim section and update season API calls |
| 2026-09-12 | `16373ef` | Update FTCTeamHubApp.swift |
| 2026-09-12 | `9dddd4e` | Update PreviewSupport.swift |
| 2026-09-12 | `46a9006` | Add files via upload |
| 2026-09-12 | `7df3308` | Add files via upload |
| 2026-09-12 | `4956c41` | Add files via upload |
| 2026-09-12 | `0f0602b` | Add files via upload |
| 2026-09-12 | `ed00024` | Update project.yml |
| 2026-09-12 | `bd5fde5` | Fix ForEach overload ambiguity in PitOpsTabView |
| 2026-09-12 | `88aef2e` | Update FirebaseSyncService.swift |
| 2026-09-12 | `f1f0b29` | Update PitOpsModels.swift |
| 2026-09-12 | `c3bb50b` | Update PitOpsModels.swift |
| 2026-09-12 | `9dae523` | Add files via upload |
| 2026-09-12 | `8c46a10` | Rename FTCTeamHub/generated-image (7).png to FTCTeamHub/Assets.xcassets/AppIcon.appiconset/ftc-team-hub-app-icon.png |
| 2026-09-12 | `ed70dc2` | Add AppIcon asset configuration for iOS |
| 2026-09-12 | `1b9ee26` | Add Contents.json for asset catalog |
| 2026-09-12 | `38edb97` | Update project.yml to enable app icon settings |
| 2026-09-12 | `b1443f3` | Add files via upload |
| 2026-09-12 | `57b167d` | Delete FTCTeamHub/Assets.xcassets/AppIcon.appiconset/ftc-team-hub-app-icon.png |
| 2026-09-12 | `917d5f3` | Rename generated-image (7) (1).png to ftc-team-hub-app-icon.png |
| 2026-09-12 | `add56c5` | Implement full notebook PDF export and sync updates |
| 2026-09-12 | `16ffeee` | Update TestingTabView.swift |
| 2026-09-12 | `3111c4a` | Add files via upload |
| 2026-09-12 | `843ecb3` | Add search button to DashboardTabView |
| 2026-09-12 | `6e932af` | Add files via upload |
| 2026-09-12 | `bfe53c8` | Update project.yml |
| 2026-09-12 | `a8e83dd` | Update project.yml |
| 2026-09-12 | `928d91f` | Update LaunchScreen.storyboard |
| 2026-09-12 | `f1f1a46` | Revise LaunchScreen with circular SF Symbol badge |
| 2026-09-12 | `641c18c` | Add files via upload |
| 2026-09-12 | `9b45e42` | Update TeamTabView.swift |
| 2026-09-12 | `99cb5e3` | Resolve logOut method issue and update reset flow |
| 2026-09-12 | `4aa3c13` | Update SecretResetTrigger.swift |

## 2. FTC-2026-2027 — build-desktop-snapshot-20260927 additions (15 commits)

| Date | Commit | Subject |
|---|---|---|
| 2026-09-27 | `34febbf` | Snapshot Desktop FTC Team Hub source for IPA build |
| 2026-09-27 | `964fbb8` | Refresh the team app visual system |
| 2026-10-05 | `b532bcf` | Polish team hub navigation and reliability |
| 2026-10-05 | `f1df365` | Apply native HIG design and data safety |
| 2026-10-05 | `48eb81f` | Fix Swift compile errors in HIG refresh |
| 2026-10-05 | `98bd79d` | Resolve SwiftUI build diagnostics |
| 2026-10-05 | `7079573` | Fix accessibility and toolbar build issues |
| 2026-10-05 | `38daa13` | Simplify reset sheet dismissal control |
| 2026-10-05 | `242cb51` | Move reset previews out of form content |
| 2026-10-05 | `f2da856` | Set launch screen storyboard entry point |
| 2026-10-05 | `bda85be` | Support all iPad interface orientations |
| 2026-10-05 | `827af67` | Build with Xcode 26 and verify simulator target |
| 2026-10-05 | `a533ffb` | Tighten Xcode 26 warning-free build checks |
| 2026-10-05 | `441fc92` | Remove inactive package cache and metadata warnings |
| 2026-10-05 | `a2996fa` | Disable unused App Intents metadata extraction |

## 3. FTC-2026-2027 — aabheer/ios-hig-command-center-revamp additions (9 commits)

| Date | Commit | Subject |
|---|---|---|
| 2026-09-27 | `9128129` | Complete FTC Team Hub sideload release |
| 2026-09-27 | `fa2dbee` | Fix iOS build errors and document public Firebase config |
| 2026-09-27 | `3739196` | Add clean 2026-27 team season experience |
| 2026-09-27 | `c452b60` | Expose sync preference on authentication manager |
| 2026-09-27 | `71c8dfe` | Backfill local records when enabling cloud sync |
| 2026-09-27 | `6b0d37e` | Polish team sign-in and add event readiness checklists |
| 2026-09-27 | `b4acd95` | Rework Wild Circuits app experience |
| 2026-09-27 | `c51b2cb` | Polish sign-in and improve dark-mode readability |
| 2026-09-27 | `06d072c` | Replace team login with native credential flow |

## 4. absingh-code/app classic app (2026-10-10, 34 commits)

> Classic-app history redacted: upstream commits `6451ab9`..`eceb86f` contained a leaked Gemini API key replaced with `REDACTED_GEMINI_API_KEY`; upstream tip `8cbc0a1` is archived as `277ea1d` (same tree). Upstream `6451ab9` maps to `4da0966`.

| Date | Commit | Subject |
|---|---|---|
| 2026-10-10 | `926258f` | Complete FTC Team Hub with Firebase, Google Sign-In, Gemini rulebook |
| 2026-10-10 | `8a2a010` | Update project.yml |
| 2026-10-10 | `1e57e35` | Update project.yml |
| 2026-10-10 | `45e010a` | Implement AssistantTabView for rulebook queries |
| 2026-10-10 | `4da0966` | Modify apiKey and update default rulebook context |
| 2026-10-10 | `2e4ae57` | Replace local password checks with Firebase Authentication |
| 2026-10-10 | `10b08d2` | Add Google sign-in and Firebase account UI |
| 2026-10-10 | `429612d` | Handle Google sign-in callbacks and gate sync on login |
| 2026-10-10 | `38d6965` | Add membership-gated Firestore security rules |
| 2026-10-10 | `f3ee677` | Stop syncing password hashes and tag roster profiles with auth UID |
| 2026-10-10 | `fb9fdaf` | Stop syncing credential hashes and filter legacy roster records |
| 2026-10-10 | `5f31912` | Allow only empty legacy hash in roster profile schema |
| 2026-10-10 | `05ed4dc` | Remove embedded Gemini key and store user key in Keychain |
| 2026-10-10 | `32d7301` | Add stricter membership and legacy credential rules |
| 2026-10-10 | `8e3bc24` | Replace preliminary Firestore rules with stricter authenticated rules |
| 2026-10-10 | `48644e4` | Document Firebase authentication and team approval setup |
| 2026-10-10 | `2889784` | Update README for Firebase auth and secure API key setup |
| 2026-10-10 | `c517288` | Add Google OAuth client IDs to Firebase iOS configuration |
| 2026-10-10 | `c19127d` | Merge pull request #1 from absingh-code/security/firebase-auth-google-firestore |
| 2026-10-10 | `ce57a79` | Fix Google Sign-In client ID mismatch with Firebase project |
| 2026-10-10 | `dad0aa8` | Auto-approve any signed-in user (remove teamMembers gate) |
| 2026-10-10 | `c7e2354` | Add Google logo on sign-in button and Gemini branding on assistant |
| 2026-10-10 | `2503894` | Fresh data store, season calendar events, floating FTC AI button, dashboard schedule |
| 2026-10-10 | `7e471ad` | Wire fresh store, season schedule on dashboard, floating FTC AI everywhere |
| 2026-10-10 | `e736735` | Include TeamCalendarEvent in preview schema and seed schedule |
| 2026-10-10 | `0a53b72` | Align season event years with 2026-27 schedule |
| 2026-10-10 | `df17f0d` | Firebase: seasonEvents collection, rules, cloud wipe guide, sync |
| 2026-10-10 | `4825814` | Add seasonEvents Firestore sync extension |
| 2026-10-10 | `258df87` | Wire seasonEvents Firebase sync on login |
| 2026-10-10 | `d5d070e` | Fix rules (safer passwordHash), force one-time local wipe, bump store |
| 2026-10-10 | `fe695a3` | Fix Gemini client: modern model, x-goog-api-key header, real error messages |
| 2026-10-10 | `1cf8bf0` | Gemini: always show HTTP status + body; dual auth (header + query) |
| 2026-10-10 | `33eed75` | One-time full wipe: local + all Firestore team collections, then seed schedule only |
| 2026-10-10 | `277ea1d` | Skip users/teamMembers in cloud wipe |

## 5. absingh-code/FTCTeamHub native app history (2026-10-09 → 2026-12-04, 49 commits)

| Date | Commit | Subject |
|---|---|---|
| 2026-10-09 | `c9c98b1` | Initial full native revamp |
| 2026-11-19 | `0f9377b` | Add reproducible unsigned iOS build and GitHub Actions packaging |
| 2026-11-19 | `aea2e37` | Build the Wild Circuits competition and team workspace |
| 2026-11-19 | `fb43cd1` | Restore the Team Hub icon and add simulator verification |
| 2026-11-19 | `cc7aaf1` | Initialize SwiftData timestamps before accessing model properties |
| 2026-11-19 | `9aa2fce` | Fix comparison row compilation and handle unknown ranks |
| 2026-11-24 | `6ccbe33` | Connect native workspace to Firebase team membership and shared records |
| 2026-11-24 | `99d2d05` | Verify collaboration and connect event scouting and stock history |
| 2026-11-24 | `ce0f721` | Preserve legacy exports and verify representative competition screens |
| 2026-11-24 | `f7dd5e9` | Exercise the native Swift workspace against Firebase emulators |
| 2026-11-24 | `84a2094` | Run the native emulator check on the iOS 26.2 runtime |
| 2026-11-29 | `572d0ba` | Build the FTC match-day dashboard and account-private watchlist |
| 2026-11-29 | `1cba084` | Verify email accounts and reopen recently authorized workspaces offline |
| 2026-11-29 | `579e522` | Add event packets, optional phone linking and local film workflows |
| 2026-11-29 | `f709917` | Add practice trials, linked repairs and a team alliance shortlist |
| 2026-11-29 | `f6b7ea5` | Coordinate internal scrimmages and repair iOS build checks |
| 2026-11-29 | `a95a17c` | Add scoped moderation, season handoff and release setup |
| 2026-11-29 | `941f0aa` | Improve offline preparation and validate scoped workspace restoration |
| 2026-11-29 | `d8c498f` | Build the iOS 27 film path and smoke test practice results |
| 2026-11-29 | `3c281b9` | Use non-TLS loopback exclusively for native Firestore emulator testing |
| 2026-11-29 | `396a40f` | Confirm match logistics and exercise accessible sign-in |
| 2026-11-29 | `69fe158` | Verify the practice count through its VoiceOver label |
| 2026-11-29 | `ce45b4a` | Isolate logistics rule checks from the revoked scout fixture |
| 2026-11-29 | `cdfd1d5` | Keep the primary sign-in label readable at accessibility sizes |
| 2026-11-29 | `c53eb04` | Keep the official Google button within its supported width |
| 2026-11-29 | `d6b0e35` | Diagnose native collaboration readiness and allow slower CI startup |
| 2026-11-29 | `bff3be9` | Log Firestore listener failures in debug builds |
| 2026-11-29 | `872052a` | Merge pull request #4 from absingh-code/fix/native-collaboration-ci |
| 2026-11-29 | `b19a45a` | Retry simulator Auth emulator readiness with bounded fresh requests |
| 2026-11-29 | `0ac35a8` | Merge pull request #5 from absingh-code/upgrade/emulator-connectivity-retry |
| 2026-11-29 | `4f237a2` | Align iOS bundle identifier with Wild Circuits Firebase registration |
| 2026-11-29 | `622cf4c` | Merge pull request #6 from absingh-code/fix/wildcircuits-bundle-id |
| 2026-11-30 | `a62761b` | Add animated Wild Circuits launch view |
| 2026-11-30 | `8bd7d63` | Present branded launch experience on cold launch |
| 2026-11-30 | `d10a4aa` | Restore inventory QR label generation and scanning |
| 2026-11-30 | `8ae6697` | Add full-season event overview and shared team calendar |
| 2026-11-30 | `96081b8` | Add local team data answers and simplify workspace invitations |
| 2026-11-30 | `f3169ef` | Polish onboarding, accept verified invites in one tap, and surface upcoming competitions |
| 2026-11-30 | `baaac26` | Integrate optional MLX text inference and add workspace search and inventory insights |
| 2026-11-30 | `0ae735e` | Fix MLX package resolution with release excluding removed example targets |
| 2026-11-30 | `9b50d5c` | Use documented MLX ChatSession API for pinned release |
| 2026-11-30 | `ec88600` | Pin MLX core and enable noninteractive package plugin builds in CI |
| 2026-12-01 | `145aff2` | Beta 7: direct verified compact model downloads, recovery controls and native launch polish |
| 2026-12-01 | `6c51817` | Beta 8: harden verification transitions, cooldowns, camera permissions and regression tests |
| 2026-12-02 | `8a1f3b3` | Beta 9: OLED design system, robot readiness and CAD, sprint board, pit battery logs and scout ergonomics |
| 2026-12-02 | `e3d8896` | Finish Beta 9 native screen polish, fix section construction and add engineering navigation smoke test |
| 2026-12-02 | `07d2d1a` | Fix battery log error-state shadowing in Beta 9 |
| 2026-12-04 | `9d8f5af` | Beta 10: native monochrome palette, evidence-linked alliance picklist, battery status and engineering quick log |
| 2026-12-04 | `bc05ca7` | Fix Practice Lab smoke test scrolling for expanded Hub |

## 6. Portfolio integration and 2.0 source commits on main (first-parent)

| Date | Commit | Subject |
|---|---|---|
| 2026-12-15 | `c1553ce` | feat(2.0): TeamHub 2.0 source, edge-case suite, and App Store readiness |
| 2026-12-15 | `76c9a07` | archive: import FTC-2026-2027 prototype history (desktop snapshot branch) |
| 2026-12-15 | `d14dbf5` | archive: import FTC-2026-2027 HIG revamp branch snapshot |
| 2026-12-15 | `e348e87` | archive: import absingh-code/app classic history under archive/app-v1 |

## Ledger totals

- Unique upstream commits: **229** (prototype main 122 + desktop additions 15 + revamp additions 9 + classic app 34 + native 49).
- Integration commits on `main`: 2.0 source/app-store commit, three archive subtree merges, and the portfolio documentation commit.
- `git rev-list --count HEAD` after the portfolio commit equals the unique upstream commits plus integration commits.
