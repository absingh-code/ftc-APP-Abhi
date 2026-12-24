# FTC Engineering Portfolio — Team Hub

**One structured home for the Team Hub app journey: three original repositories, 229 upstream commits, 24 real 2.0 CI screenshots, 30 App Store submission screenshots, 176 emulator tests, 41 Swift unit-bundle tests, a live shared backend and the current 2.0 SwiftUI app with its December 23 "Obsidian & Titanium" design pass.**

**Live repository:** [github.com/absingh-code/ftc-APP-Abhi](https://github.com/absingh-code/ftc-APP-Abhi) (branch `main`; renamed from `ftc-engineering-portfolio`, old links redirect). The app bundles its Privacy Policy, Terms of Use and Support inside the app (no GitHub or web links) and opens Mail to ftc36611@gmail.com for contact.

Team Hub is a native iOS/iPadOS workspace for FIRST Tech Challenge teams. It covers match-day briefings, scouting, team lookup, watchlists, engineering records, robot readiness, practice, team chat, match film, an on-device assistant, and coordinator-only finance and operations.

> **App Store status:** Team Hub 2.0 (11) is frozen at commit `c3f9b09`, and its shared Firebase backend is live at `wild-circuits-team-hub`. The paid Apple Developer membership is active. App ID `com.wildcircuits36611.teamhub` with Sign in with Apple, Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key are created. Workflow run `51435711687` on `c3f9b09` produced the three App Store screenshot sets: 10 screens per device, 30 PNGs in [`docs/app-store/screenshots/`](docs/app-store/screenshots/), reviewed. The listing name is `FTC Workspace` (iOS only; the iPad app is offered on Apple silicon Macs as Designed for iPad). All four Apple secrets are now set in GitHub (verified 2026-12-24), along with the Firebase plist secret. The signed workflow now works: run `51501641803` (run 3, commit `7323020`) archived, cloud-signed, verified and **uploaded build 2.0 (13) to App Store Connect** on 2026-12-24 (artifact `FTCTeamHub-app-store-3`, SHA-256 `6ee88559…21599349`). The owner tested build 13 on TestFlight; commit `32f2b9d` now ships bundled in-app legal documents with a first-launch Agree gate and Create Account checkbox, Mail contact to `ftc36611@gmail.com`, Mentor and Coach roles, a single-line invite role list, display-name capture, an invite link card and a parts catalog picker. Signed run 4 (`51517258062`, attempt 2) uploaded build **2.0 (14)** on 2026-12-24 (artifact `FTCTeamHub-app-store-4`, SHA-256 `be0280dc…d450e8`). Run `51493182234` (run 1, commit `637609b`) failed in the archive because automatic signing asked for a development profile, and run `51498210424` (run 2, build 12, commit `f279b68`) exported a valid signed IPA but stopped at the `codesign -dv` authority check on macOS 26.6; `f279b68` fixed the signing path and `7323020` uses `codesign -dvv`. It is **not ready to submit yet**: the TestFlight device tests, the Firebase Apple provider, the screenshot upload, the App Store Connect listing and App Review are still open. Start with [`APP_STORE_SUBMISSION_GUIDE.md`](APP_STORE_SUBMISSION_GUIDE.md) and [`docs/app-store/submission-runbook.md`](docs/app-store/submission-runbook.md); the audit is in [`docs/app-store/README.md`](docs/app-store/README.md).

**Visual portfolio page:** open [`index.html`](index.html) in a browser, or enable GitHub Pages on `main` (root) to publish it at `https://absingh-code.github.io/ftc-APP-Abhi/`.

---

## Portfolio map

| Start here | What it contains |
|---|---|
| **[portfolio/timeline.md](portfolio/timeline.md)** | Chronological story from the Sep 5 prototype to Team Hub 2.0, with dates, commit IDs and honest screenshot coverage |
| **[portfolio/changelog.md](portfolio/changelog.md)** | Detailed explanation of every major change and addition, grouped by era and feature |
| **[portfolio/commit-history.md](portfolio/commit-history.md)** | Complete ledger of all 233 upstream and integration commits grouped by repository stream; later docs-only commits are not listed |
| **[portfolio/repositories.md](portfolio/repositories.md)** | Repository lineage, branch inventory, merge method and provenance |
| **[portfolio/screenshots.md](portfolio/screenshots.md)** | All 24 real 2.0 CI simulator captures and the remaining screenshot gaps |
| **[portfolio/architecture.md](portfolio/architecture.md)** | 2.0 architecture, roles, finance boundary, offline model and verification design |
| **[portfolio/app-store.md](portfolio/app-store.md)** | App Store readiness summary and blockers |
| **[archive/README.md](archive/README.md)** | Notes on the two archived upstream repositories and preserved branches |
| **[docs/README.md](docs/README.md)** | Full technical documentation for the app: release, operations, schema, architecture, account lifecycle, assistant, known limits |
| **[docs/remaining-plan.md](docs/remaining-plan.md)** | Ranked plan for the remaining master-prompt domains |
| **[index.html](index.html)** | Self-contained visual portfolio page with timeline and screenshot gallery |

## At a glance

| Metric | Value |
|---|---|
| Repositories merged | **3** (`FTC-wildcircuits/FTC-2026-2027`, `absingh-code/app`, `absingh-code/FTCTeamHub`) |
| Upstream commits preserved | **229** across four branch streams |
| Current app version | **2.0 (11)** with the Dec 23 Obsidian & Titanium pass, frozen at commit `c3f9b09`; CI run `51236013009` built two **unsigned** IPAs; App Store signed-release and screenshot workflows are in place; the signed workflow archives unsigned and cloud-signs at export, and **uploaded build 2.0 (13) to App Store Connect** (run `51501641803`, commit `7323020`, artifact `FTCTeamHub-app-store-3`; the workflow sets build = 10 + run number; TestFlight processing); all four Apple secrets are set; 30 App Store screenshots (run `51435711687`) captured and reviewed |
| Live backend | `wild-circuits-team-hub` (Firebase iOS app, Email/Password + Google enabled, Firestore rules and index override deployed, REST smoke test passed; Apple provider pending) |
| Firestore/Auth emulator tests | **176/176 passing** (14 collaboration + 162 edge-case tests; rules and schema unchanged on Dec 21) |
| CI tests | **41 tests in the unit bundle** (22 general including the content safety test + 2 native integration + 17 direct `createTeam`/`acceptInvite` tests) and **15 UI tests** (14 smoke plus the App Store screenshot capture); CI run `51515100972` attempt 2 on commit `32f2b9d` passed them; CI run `51422918880` on `2d59f85` passed them (only the Settings screenshot test failed, fixed in `c3f9b09`); see [What is verified](#what-is-verified-and-what-is-not) |
| Real CI screenshots | **24** internal (iPhone 17 Pro, iOS 26.2, CI run `51236013009`, Dec 23 launch splash and palette) |
| App Store screenshots | **30** submission PNGs in `docs/app-store/screenshots/` (10 screens per device; iPhone 17 Pro Max 1320×2868, iPhone 17 Pro 1206×2622, iPad Pro 13-inch (M5) 2064×2752; workflow run `51435711687`, commit `c3f9b09`, iOS 26.5) |
| Swift source files | 76 app Swift files; 41 tests in the unit bundle (22 general + 2 native integration + 17 direct onboarding), 14 UI smoke tests plus the App Store screenshot capture |
| Static checks | `swift-sanity.py`, `static-audit.py` self-test and audit, source manifest for 84 files |
| App Store | Live backend, CI compile/tests, unsigned IPAs, the three 10-screen App Store sets and the signed upload of **2.0 (13)** to App Store Connect (run `51501641803`, TestFlight processing) verified; **TestFlight build 13 not yet opened on a device; Firebase Apple provider, device tests, screenshot upload and App Store Connect listing still required** (listing name `FTC Workspace`, iOS only) |

## Real screenshots (2.0 CI build)

These are real simulator captures from the 2.0 (11) app at commit `07595fb` (CI run `51236013009`), exported from the CI `FTCTeamHub-simulator-results` artifact, not mockups. See [`portfolio/screenshots.md`](portfolio/screenshots.md) for all 24 and the remaining gaps. The separate App Store sets (large iPhone, medium iPhone, 13-inch iPad; 10 screens each) are in [`docs/app-store/screenshots/`](docs/app-store/screenshots/README.md); they include the fixture match at 4:30 PM EST, the scouting row, the sign-in legal footer and the Settings About credit.

> **These captures show the December 23 "Obsidian & Titanium" pass:** the full-bleed obsidian launch splash with a small centered frosted-glass orb and no text, the slimmer `HubMark`, cool obsidian and alabaster surfaces, and monochrome Obsidian as the default accent (white actions on dark, black on light). They also include the rebuilt sign-in with the four-color vector Google button, focus-first Home, Hub with the invite action, the invite sheet before and after Create Invitation is tapped, Team Access Join and Create in light mode, and the Appearance studio with the Cobalt accent and the Clock control set to 24-hour, both above the floating tab bar. None of the captures come from a physical device, iPad or compact iPhone.

| Launch splash (dark) | Home (light) | Match Day Brief (dark) | Sign-in (light) |
|---|---|---|---|
| ![Launch splash dark](docs/screenshots/launch-splash-dark.png) | ![Home light](docs/screenshots/today-light.png) | ![Match Day Brief dark](docs/screenshots/match-day-brief-dark.png) | ![Sign-in light](docs/screenshots/sign-in-light.png) |

**Screenshot gaps:** the September prototype and October classic app have no committed UI screenshots. The 24 internal 2.0 captures come from one simulator size (iPhone 17 Pro, iOS 26.2); the App Store sets add iPhone 17 Pro Max, iPhone 17 Pro and iPad Pro 13-inch (M5) captures of ten screens on iOS 26.5 (including the sign-in legal footer and Settings → About credit, run `51435711687`), but compact iPhone, landscape, VoiceOver and physical-device captures are still missing. Robot Issue bottom clearance for the iOS 26 floating tab bar is verified by the UI test and the fresh capture. Home, Match Day Brief and Hub use the same bottom inset, but captures at the top of scroll still show content behind the glass bar; confirm on device. The 24 internal captures remain build evidence and are not the App Store submission sets.

## The story in four paragraphs

1. **Prototype (Sep 5–Oct 5, 2026) — `FTC-wildcircuits/FTC-2026-2027`.** The app starts as a SwiftUI test project with SwiftData models, scouting, tasks, notebook, ideas, chat and Firebase sync. Two parallel HIG/desktop branches add refresh work, Xcode 26 builds, iPad orientations and sideloading docs (122 main commits + 15 desktop + 9 HIG branch commits).
2. **Classic app (Oct 10, 2026) — `absingh-code/app`.** Firebase Authentication and Google Sign-In replace local password checks; rules become membership-gated; the embedded Gemini key moves to the Keychain; season events sync and a cloud wipe service ship (34 commits). A leaked Gemini API key found in upstream classic-app history was redacted when the archive was imported, so its archived tip is `277ea1d` (same tree as original upstream `8cbc0a1`). The upstream repo branches were also cleaned on 2026-12-16, and the key was verified invalid on 2026-12-17 (HTTP 401 from the Gemini API). The cloud Gemini assistant is later retired.
3. **Native revamp (Oct 9–Dec 4, 2026) — `absingh-code/FTCTeamHub`.** A native rewrite grows through match-day, scouting, watchlist, practice, repairs, scrimmages, moderation, calendar, local MLX assistant, Beta 7–10 and an OLED/monochrome design system. CI run `47477616515` produces the verified unsigned 1.5 (10) IPA and 17 screenshots (49 commits).
4. **Team Hub 2.0, live backend and CI build (Dec 15–20, 2026).** Operations (budget, ledger, procurement, part plan, meetings), coordinator-only `financeRecords` privacy, any-team creation/invites with workspace codes, Apple Sign-In and account deletion source work, Console UI, 160 edge-case tests (174 total), App Store readiness fixes, and the merge of all three repositories with preserved history. On Dec 17 the shared Firebase backend `wild-circuits-team-hub` went live, CI run `50231836590` passed all four jobs and built two verified unsigned 2.0 (11) IPAs, commit `1db9702` fixed a SwiftData bug that reset `updated` timestamps to 2001 on all nine affected models, commit `c68c989` added coordinator removal of reported chat messages with a native moderation test and an audit guard against stored `updated` fields, and commits `2217e58` through `d814a6d` fixed deleted-message removal from open chats, tracked the live Firebase client config so a fresh Mac build signs in with no setup, added iOS 26 tab bar clearance, and stabilized the UI tests. CI run `50231836590` confirms all four jobs pass. On Dec 20, commit `bac18cc` hardened team creation and join edge cases, added real email/password setup and join tests, and moved all live links to the renamed `ftc-APP-Abhi` repository; CI run `50586177643` passes all four jobs with 20 unit tests and both unsigned IPAs verified. On Dec 21, commit `b8b7781` added a `TeamOnboardingBackend` seam with **15 direct Swift tests** for `createTeam`/`acceptInvite` (35 unit tests total), invite links that survive sign-in and auto-join, a bespoke design system (Editorial Stone & Alabaster light, Tactile Obsidian dark, curated Signal/Cobalt/Emerald/Obsidian accents, 1px hairlines), the `HubMark` vector logo with a matching regenerated app icon and launch image, an Appearance studio (surface, accent, 12h/24h clock), a rebuilt dual-mode Join/Create Team Access flow and focus-first Home and Hub screens; the membership refresh race was fixed and no Firestore rules or schemas changed. CI run `50932046680` on commit `19e5d12` passes all four jobs with 38 unit-bundle tests (21 general + 2 native integration + 15 direct onboarding), 13 UI smoke tests, 176/176 emulator tests and two unsigned 2.0 (11) IPAs built; the 23 simulator captures were refreshed from run `50910349742` (`5e1e9c5`). Commit `5e1e9c5` splits the Team Access and studio UI tests, scrolls the studio capture so the Clock control and its selected 24-hour pill sit above the floating tab bar, shortens the sign-in hero and studio copy, makes studio changes instant, removes the launch-view animation and adds Home pull-to-refresh through `CompetitionWorkspace.refreshAll()` with the cache bypassed. Commit `19e5d12` adds the Home loading skeleton and a Schedule unavailable notice with Retry, routes stale and Events refreshes through `refreshAll()`, and adds `testRefreshAllBypassesCacheAndPublishesFreshEvents` (21 general unit tests). An earlier run on `b8b7781` caught a compile error in the Hub invite sheet (fixed in `f40fc85`), and the next run caught a Hub navigation regression that caused a SwiftData update loop on Pit screens plus an invite-role message mismatch (both fixed in `94138ae`, with a new audit check for the `HubArea` links). On Dec 23, commit `07595fb` (CI run `51236013009`) replaces the launch image with the full-bleed obsidian splash and its code-drawn frosted orb, slims `HubMark`, moves to the Alabaster/Obsidian & Titanium palettes with monochrome Obsidian as the default accent, smooths press, segment and root transitions, and passes all four jobs with 38 unit-bundle tests, 14 UI smoke tests and 176/176 emulator tests; the 24 captures were refreshed from that run.

Read the detailed version in [`portfolio/timeline.md`](portfolio/timeline.md) and [`portfolio/changelog.md`](portfolio/changelog.md).

## Repository structure

```text
.
├── README.md                  ← this portfolio landing page
├── index.html                 ← visual portfolio page (timeline + gallery)
├── App/ Core/ Features/ ...   ← Team Hub 2.0 source (newest app at root)
├── Resources/PrivacyInfo.xcprivacy
├── firebase/                  ← Firestore rules, indexes, emulator suites (176 tests)
├── docs/                      ← full app documentation + docs/app-store/
├── portfolio/                 ← timeline, changelog, commit ledger, screenshots, architecture
├── archive/
│   ├── ftc-2026-2027/         ← prototype snapshot (desktop branch tip a2996fa) with full history
│   ├── ftc-2026-2027-hig-revamp/ ← parallel HIG branch snapshot (06d072c)
│   └── app-v1/                ← classic app snapshot (277ea1d; redacted history, same tree as upstream 8cbc0a1)
├── release/                   ← verified 1.5 (10) unsigned IPAs + CI evidence; 2.0 IPAs are CI artifacts
├── scripts/                   ← configure-firebase, build/test, static audit, swift sanity, verify-ipa
├── project.yml                ← XcodeGen project (2.0 build 11)
└── Tests/ UITests/            ← Swift unit/UI tests (need macOS/Xcode)
```

The root is the newest native app so it can be opened directly on macOS. The archived repositories are read-only reference snapshots; XcodeGen does not scan them.

## Run on a Mac (no Firebase setup)

The live `wild-circuits-team-hub` Firebase client config is tracked at `Resources/GoogleService-Info.plist`, and `Resources/Info.plist` has the matching Google callback. A fresh download can sign in and create a team without any Firebase console setup.

1. Install Xcode 26.6 or newer from the App Store. Open it once.
2. Download this repo and open **Terminal** in its folder.
3. Run:
   ```bash
   xcodegen generate
   open FTCTeamHub.xcodeproj
   ```
   If `xcodegen` is missing, run `brew install xcodegen` first.
4. In Xcode select scheme **FTCTeamHub**, pick an iPhone simulator, and click **Run**.
5. In the app choose **Continue with Email**, create an account, open the verification email, then create a team (team name, team number, workspace code). Google sign-in is enabled on the live backend. Sign in with Apple needs a signed build with the Apple capability and the Firebase Apple provider configured.

No Firebase file download is needed. For a physical device, signed archive, custom Firebase project or App Store submission, follow [`docs/signed-build.md`](docs/signed-build.md), [`docs/app-store/README.md`](docs/app-store/README.md) and [`docs/release.md`](docs/release.md).

```bash
# Optional: run the full simulator test suite (needs macOS + Xcode)
xcodegen generate
bash scripts/test-ios.sh
```

Already done for 2.0: the app source is frozen at commit `c3f9b09`; the live backend `wild-circuits-team-hub` has the iOS app (`com.wildcircuits36611.teamhub`), Email/Password and Google providers, deployed Firestore rules and the `records.data` index override. CI runs `50586177643` (commit `bac18cc`), `50932046680` (commit `19e5d12`) and `51236013009` (commit `07595fb`) passed all four jobs. CI run `51422918880` on `2d59f85` passed 176/176 emulator tests, the `film-ipa` build, 39 unit-bundle tests and 14 UI smoke tests; only the App Store Settings screenshot test failed, and `c3f9b09` fixed it (the iPhone screenshot job on `c3f9b09` passed; the full CI rerun was cancelled in the macOS runner queue). Screenshot run `51435711687` on `c3f9b09` produced 30 reviewed App Store PNGs (10 screens per device) in `docs/app-store/screenshots/`. The paid Apple Developer membership is active; the App ID, Services ID and Sign in with Apple key are created, the App Store Connect Admin Team API key is created, and all four Apple GitHub secrets are set (verified 2026-12-24). The signed workflow first ran on 2026-12-24: run `51493182234` (run 1, commit `637609b`) lost attempt 1 to the macOS runner queue (cancelled after 15 minutes with no steps) and failed attempt 2 in `xcodebuild archive` because automatic signing asked Apple for an iOS App Development profile and the team has no registered devices. Commit `f279b68` archives unsigned, ad-hoc signs embedded frameworks and the app with `scripts/Device.entitlements`, and cloud-signs at export. Run `51498210424` (run 2, build 12) then archived and exported a valid signed IPA, but stopped before upload because `codesign -dv` prints no `Authority=` lines on macOS 26.6. Commit `7323020` switches the check to `codesign -dvv`. Run `51501641803` (run 3, build 13, commit `7323020`) **passed every step and uploaded the signed 2.0 (13) IPA to App Store Connect** (artifact `FTCTeamHub-app-store-3`, 31,292,015 bytes, SHA-256 `6ee88559fca23c6f22a91daee6d225f0b842c22e410e9f698107b26921599349`); the downloaded IPA passes `verify-ipa.py --signed` and is signed by `Apple Distribution: Vivek Kadam (63A8R325TS)` with the App Store profile, `beta-reports-active`, `get-task-allow=false` and the Sign in with Apple entitlement. TestFlight processing is on Apple's side.

Still required before submission (step-by-step guide: [`docs/app-store/submission-runbook.md`](docs/app-store/submission-runbook.md)):

1. Confirm the App Store Connect record: the accepted upload of build 13 confirms a record exists for `com.wildcircuits36611.teamhub`. Check that the name is `FTC Workspace`, platform iOS only, SKU `wildcircuits-teamhub-2`.
2. Open App Store Connect → **TestFlight** and wait for build **2.0 (13)** to finish processing (about 10–30 minutes). Add yourself as an internal tester and install it on an iPhone and an iPad (iOS/iPadOS 17 or later).
3. Save the Apple provider fields (Services ID + OAuth code flow for revocation) in Firebase Authentication for `wild-circuits-team-hub`. The App ID with Sign in with Apple, Services ID and Sign in with Apple key are already created. Build 13 carries the Sign in with Apple entitlement, but the Firebase provider save cannot be checked from this repository.
4. Run the live-account matrix on TestFlight build 2.0 (13): interactive Google/Apple/email sign-in, verification email delivery, password reset, create team, invite + workspace code, 17-member team, multi-team isolation, finance denial, offline member and coordinator paths, account deletion/reauth, QR scanner, film import, optional MLX download, VoiceOver and large text.
5. Review and upload the committed ten-screen App Store sets (30 PNGs; run `51435711687`; 6.3-inch iPhone medium required by Apple, 13-inch iPad required, 6.9-inch iPhone optional) from `docs/app-store/screenshots/` with the listing text in [`docs/app-store/app-store-listing.md`](docs/app-store/app-store-listing.md) and the App Privacy answers in [`APP_STORE_SUBMISSION_GUIDE.md`](APP_STORE_SUBMISSION_GUIDE.md). Run GitHub Actions → **App Store screenshots** again after any UI change.
6. Complete the App Store Connect listing using [`docs/app-store/review-notes.md`](docs/app-store/review-notes.md), select build **2.0 (13)**, and add the seeded reviewer accounts and the demo credentials kept outside this repository.
7. Enable Firebase App Check for production. Migrate legacy finance documents only if importing old `records` data.

### Run the checks that work on any host

```bash
python3 scripts/swift-sanity.py
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py
# Firestore/Auth emulator (Node 22 + Java 21):
cd firebase && pnpm install && cd ..
node firebase/node_modules/firebase-tools/lib/bin/firebase.js emulators:exec \
  --only firestore,auth --project demo-ftcteamhub \
  "node --test --test-reporter=spec firebase/workspace.test.mjs firebase/edge-cases.test.mjs"
```

Expected: Swift structural check passes; static audit passes; emulator reports **176/176**. These are source-level checks, not an Xcode build or device test.

## What is verified and what is not

**Verified (GitHub Actions macOS CI, live backend REST checks, this Windows host)**

- GitHub Actions run `51236013009` on commit `07595fb` (December 23 "Obsidian & Titanium" pass: launch splash, slim `HubMark`, cooler palette, monochrome Obsidian default, smoother transitions): **all four jobs pass** — `firebase`, `ipa`, `film-ipa` and `simulator`. GitHub cancelled the `simulator` job twice while it waited for a macOS runner (capacity), and it passed on the third attempt. The simulator job runs **38 tests in the unit bundle** (21 `FTCTeamHubTests` + 2 native integration + 15 direct `TeamOnboardingTests`) and **14 UI smoke tests** (including `testLaunchSplash`), all passing (`** TEST SUCCEEDED **`); the emulator passes **176/176**; both unsigned 2.0 (11) IPA artifacts (`FTCTeamHub-unsigned-ipa` and `FTCTeamHub-xcode27-unsigned-ipa`) were downloaded and passed `verify-ipa.py` with matching `sha256.txt`; the built Info.plist carries only `UILaunchScreen.UIColorName = LaunchBackground`. Earlier run `50932046680` on commit `19e5d12` also passed all four jobs.
- App Store screenshot workflow run [`51435711687`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51435711687) on commit `c3f9b09` (Xcode 26.6, iOS 26.5): **passed** on attempt 5. GitHub cancelled queued jobs for macOS capacity on earlier attempts; the iPhone 17 Pro Max job passed on attempt 2, the iPhone 17 Pro job passed on attempt 4, and the iPad Pro 13-inch (M5) job passed on attempt 5. `FTCTeamHubUITests/AppStoreScreenshotTests.testCaptureAppStoreScreenshots` passed on iPhone 17 Pro Max (1320×2868, 285.933 s), iPhone 17 Pro (1206×2622, 288.654 s) and iPad Pro 13-inch (M5) (2064×2752, 177.074 s), 10 PNGs per device; all 30 PNGs pass the exporter's size checks, were downloaded, and were visually reviewed.
- CI run `51422918880` on commit `2d59f85`: `firebase` passed 176/176, `film-ipa` passed, and the simulator job passed **39 unit-bundle tests** (22 general including content safety + 2 native integration + 15 direct onboarding) and **14 UI smoke tests**. Only `AppStoreScreenshotTests` failed on the Settings scroll; `c3f9b09` fixed it with Settings accessibility IDs and controlled drags, and the iPhone screenshot job on `c3f9b09` passed. The full CI rerun on `c3f9b09` was cancelled in the GitHub runner queue.
- Historical: GitHub Actions run `50586177643` on commit `bac18cc`: **all four jobs pass** — `firebase`, `ipa`, `film-ipa` and `simulator`.
- Simulator tests (iPhone 17 Pro, iOS 26.2): runs `50724122806` on `7e19bca`, `50727267493` on `1f13ce7`, `50730950585` on `24defaa`, `50932046680` on `19e5d12` and `51236013009` on `07595fb` pass **38 tests in the unit bundle** (21 `FTCTeamHubTests` + 2 native integration + 15 direct `createTeam`/`acceptInvite` tests); the earlier runs have **13 UI smoke tests** and the Dec 23 run has **14** (including `testLaunchSplash`); the Dec 20 run `50586177643` had 20 unit tests.
- Both unsigned 2.0 (11) IPAs from the Dec 20 run `50586177643` (commit `bac18cc`) were downloaded and verified: bundle `com.wildcircuits36611.teamhub`, version 2.0, build 11, minimum iOS 17.0, embedded `wild-circuits-team-hub` Firebase plist, matching Google URL scheme, embedded `PrivacyInfo.xcprivacy` (tracking off, 7 data types) and `ITSAppUsesNonExemptEncryption = false`; SHA-256 values match each artifact's `sha256.txt`. The Dec 23 run `51236013009` IPAs were downloaded and verified with `verify-ipa.py`: 2.0 (11), iOS 17.0 minimum, embedded Firebase plist and Google URL scheme, privacy manifest, compiled asset catalog and the obsidian-only launch screen pass; their SHA-256 values match each artifact's `sha256.txt` and `commit.txt` reads `07595fbd6bb9ca8dd6328bcb658e94d0d8480a9a`. The Dec 21 run artifacts were not downloaded for inspection.
- Real simulator captures: **24** internal captures refreshed from CI run `51236013009` (commit `07595fb`, iPhone 17 Pro, iOS 26.2) and copied to `docs/screenshots/`; they show the Dec 23 launch splash, slim `HubMark`, monochrome Obsidian default, cooler surfaces and the rebuilt screens. The **30 App Store PNGs** in `docs/app-store/screenshots/` come from screenshot run `51435711687` (commit `c3f9b09`, iPhone 17 Pro Max, iPhone 17 Pro, iPad Pro 13-inch (M5), iOS 26.5) and show ten screens per device, including the sign-in legal footer, Settings Legal & Support with the About creator credit, and the fixture match at 4:30 PM EST. Physical-device, compact-iPhone, landscape and VoiceOver captures are still missing.
- Live backend `wild-circuits-team-hub` smoke test (REST, 2026-12-17): unauthenticated workspace read returned 403; a new verified email/password account atomically created a workspace, admin member and membership index; it posted a chat message and read it back with the automatic single-field index; test data and account were deleted.
- Firestore/Auth emulator: **176/176 tests pass** (14 collaboration + 162 edge cases, including real email/password create-team, invite, join and rejoin flows).
- `swift-sanity.py`: 73 Swift files, 271 top-level types, 24 SwiftData models, 55 views — pass.
- `static-audit.py`: 0 failures; privacy manifest, export key, opaque 1024 RGB icon, rules markers, required docs, secret scan, the onboarding seam, 15 direct onboarding tests, `ftcteamhub` URL scheme, the slim `HubMark` vector mark (old logo asset removed), the obsidian launch screen and text-free code-drawn orb splash, launch-only gradients, tilt-free press feedback, the new alabaster/obsidian tokens, monochrome Obsidian default, Appearance studio, the Hub `HubArea` navigation guard, split Team Access/studio UI tests, the studio drag and tab-bar assertion, the Home refresh path, the Home loading skeleton/error Retry, the 24 internal-screenshot set, the App Store signed-release workflow and export template, the App Store screenshot workflow, the 30 App Store screenshot filenames and pixel sizes (10 per set), and the 84-file source manifest pass.
- Post-audit hardening (commits `7e19bca` in CI run `50724122806`, `1f13ce7` in run `50727267493`, `24defaa` in run `50730950585`, and `5bf4193` in run `50837144500`; all four jobs pass on each): pending invites clear on sign-out, on account deletion and through a Remove invite action in Team Access; segmented pill, copy pill and link rows are 44-point tap targets; Hub has one Invite a Teammate action; the stock `GoogleSignInButton` on sign-in and account deletion is replaced by a vector `GoogleGlyph` inside design-system buttons, with the shared `GoogleButtonLabel`. `68dd0f5` and `5bf4193` add the six captures and two UI tests (12 UI smoke tests, 23 captures) and redraw the Google G from the official four-color geometry; `5bf4193` also restores the Join a Team / Create a Team segment labels (one container label had hidden both), gives disabled primary and secondary actions a matte raised style, and removes the overlapping invite toast so the Invitation ready card is the only confirmation. `5e1e9c5` (CI run `50910349742`, all four jobs pass) splits the Team Access and studio UI tests, adds bottom tab-bar clearance to the studio, scrolls the studio capture so the Clock control and its selected 24-hour pill sit above the floating tab bar, shortens the sign-in hero and studio copy, applies studio changes instantly, makes the launch view static and adds Home pull-to-refresh through `CompetitionWorkspace.refreshAll()` with the cache bypassed. `19e5d12` (CI run `50932046680`) adds the Home next-match loading skeleton and a Schedule unavailable DataNotice with Retry, makes `refreshAll()` the single refresh path (stale refresh and Events pull-to-refresh route through it), adds `testRefreshAllBypassesCacheAndPublishesFreshEvents` (38 unit-bundle tests) and makes the studio UI test assert the floating tab bar exists before the frame check.

**Not verified or not done**

- TestFlight build 2.0 (13) on a device: the signed archive, signed IPA and upload are done (run `51501641803`, commit `7323020`, artifact `FTCTeamHub-app-store-3`; Apple Distribution, App Store profile, `beta-reports-active`, Sign in with Apple entitlement, `verify-ipa.py --signed` PASS), but the build was not opened on an iPhone or iPad and App Store Connect processing was not checked. The CI IPAs are unsigned and cannot be installed on a stock iPhone. The upload log warned that five framework dSYMs (FirebaseFirestoreInternal, absl, grpc, grpcpp, openssl_grpc) were not in the archive, so those crash frames will not symbolize; the app and upload are not affected.
- Interactive Google or Apple sign-in, verification-email delivery, password reset, in-app account deletion/reauth, and phone linking on a live account.
- Physical-device testing, iPad/compact iPhone/landscape layouts, VoiceOver, camera/QR scanning, film import/playback, and MLX model download.
- Visual review on a device or Mac of the December 23 Obsidian & Titanium pass beyond the 24 simulator captures: no pass on the splash transition in motion or the new screens in VoiceOver, compact iPhone, iPad, landscape or Reduce Motion, and no committed captures of the Signal or Emerald accents, the dark Appearance studio, other surface modes, Operations, coordinator finance, account deletion or live sign-in.
- Appearance, accent, 12h/24h clock and Local Assistant preferences are device-local `UserDefaults` values; they are not synced to a Firestore profile (the deployed rules have no user-profile document).
- Uploading the committed App Store screenshots, App Store Connect listing/metadata and demo accounts, App Review, TestFlight device testing (build 13 is uploaded and processing), and the Firebase Apple provider save.
- App Check enforcement, and legacy finance migration on live data (only needed if importing old `records`).

## Key security and privacy notes

- **Coordinator-only finance:** `admin` and `mentor` are the only roles allowed to read/write `financeRecords`. Non-coordinators never start that listener; local finance data is purged fail-closed; coordinator workspaces require an online role check; legacy finance kinds in `records` are skipped client-side. Pre-2.0 finance docs in `records` must be migrated (see `docs/migration.md` §6b) because Firestore cannot filter a collection `list` by kind.
- **Live shared backend:** a verified account can create its own team workspace in the app against the shared `wild-circuits-team-hub` Firebase project. Teams do not need their own Firebase setup. Self-hosting or signing with a different Firebase project is documented in `docs/signed-build.md`.
- **No cloud AI in the current app:** optional Local Assistant runs on device (Apple Foundation Models or MLX Qwen 2.5 0.5B 4-bit). Archived classic app code contains historical Gemini work only under `archive/app-v1/`.
- **No tracking/ads/analytics SDKs; no in-app purchases.** Team Hub is 100% free. Privacy Policy, Terms of Use, Support, App Privacy answers and review notes are in [`APP_STORE_SUBMISSION_GUIDE.md`](APP_STORE_SUBMISSION_GUIDE.md) and `docs/app-store/`.
- **Account deletion:** in-app deletion with reauthentication, sole-administrator handoff, invite cancellation, Firebase account deletion and local cleanup retry exists in source. Team-owned records and inactive display names remain as disclosed in the privacy policy.
- **Secrets:** root tracks the live public Firebase client config at `Resources/GoogleService-Info.plist` so local builds work with no setup; CI can override it with a secret. No private keys or signing material found. Archived prototype/classic snapshots include their original public Firebase client plist from upstream; restrict old API keys if reused.

## Provenance and license

- Merged upstream repositories: `https://github.com/FTC-wildcircuits/FTC-2026-2027`, `https://github.com/absingh-code/app`, `https://github.com/absingh-code/FTCTeamHub`.
- Live repository: `https://github.com/absingh-code/ftc-APP-Abhi` (branch `main`; renamed from `ftc-engineering-portfolio`; in-app legal documents are bundled and contact opens Mail to ftc36611@gmail.com).
- Released under the MIT License; see [LICENSE](LICENSE). Upstream snapshots in `archive/` are kept for provenance.
- Team Hub is an independent FTC team project and is not affiliated with, sponsored by, or endorsed by FIRST. Public competition data comes from FTCScout; verify official results with FIRST.
