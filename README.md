# FTC Engineering Portfolio — Team Hub

**One structured home for the Team Hub app journey: three original repositories, 229 upstream commits, 17 real CI screenshots, 174 emulator tests and the current 2.0 SwiftUI source.**

**Live repository:** [github.com/absingh-code/ftc-engineering-portfolio](https://github.com/absingh-code/ftc-engineering-portfolio) (branch `main`). The Privacy Policy, Support and issue links used by the app are live and verified HTTP 200.

Team Hub is a native iOS/iPadOS workspace for FIRST Tech Challenge teams. It covers match-day briefings, scouting, team lookup, watchlists, engineering records, robot readiness, practice, team chat, match film, an on-device assistant, and coordinator-only finance and operations.

> **App Store status:** the 2.0 source is prepared for a Mac verification pass. It is **not ready to submit yet**: no 2.0 compile/archive, signed build, device test, App Store screenshots or App Store Connect record exists. Read the verdict and checklist in [`docs/app-store/README.md`](docs/app-store/README.md).

**Visual portfolio page:** open [`index.html`](index.html) in a browser, or enable GitHub Pages on `main` (root) to publish it at `https://absingh-code.github.io/ftc-engineering-portfolio/`.

---

## Portfolio map

| Start here | What it contains |
|---|---|
| **[portfolio/timeline.md](portfolio/timeline.md)** | Chronological story from the Sep 5 prototype to Team Hub 2.0, with dates, commit IDs and honest screenshot coverage |
| **[portfolio/changelog.md](portfolio/changelog.md)** | Detailed explanation of every major change and addition, grouped by era and feature |
| **[portfolio/commit-history.md](portfolio/commit-history.md)** | Complete ledger of all 233 upstream and integration commits grouped by repository stream; later docs-only commits are not listed |
| **[portfolio/repositories.md](portfolio/repositories.md)** | Repository lineage, branch inventory, merge method and provenance |
| **[portfolio/screenshots.md](portfolio/screenshots.md)** | All 17 real 1.5 CI simulator captures and the gaps before 2.0 screenshots exist |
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
| Current app version | **2.0 (11)** source; last built artifact is **1.5 (10)** unsigned IPA from `bc05ca7` |
| Firestore/Auth emulator tests | **174/174 passing** (14 collaboration + 160 edge-case tests) |
| Real CI screenshots | **17** (iPhone 17 Pro, iOS 26.2, 1.5 build) |
| Swift source files | 66 app Swift files; 18 unit tests, 1 native integration test, 10 UI smoke tests in source |
| Static checks | `swift-sanity.py`, `static-audit.py` self-test and audit, source manifest for 78 files |
| App Store | Source blockers fixed (privacy manifest, export key, policy/support/listing docs); **build/signing/live tests still required** |

## Real screenshots (1.5 build)

These are real simulator captures from the native 1.5 (10) release commit `bc05ca7`, not mockups. See [`portfolio/screenshots.md`](portfolio/screenshots.md) for all 17 and the documented layout issues that still need work.

| Home (light) | Match Day Brief (dark) | Engineering Sprint (dark) | Sign-in (light) |
|---|---|---|---|
| ![Home light](docs/screenshots/today-light.png) | ![Match Day Brief dark](docs/screenshots/match-day-brief-dark.png) | ![Engineering Sprint dark](docs/screenshots/engineering-sprint-dark.png) | ![Sign-in light](docs/screenshots/sign-in-light.png) |

**Screenshot gaps:** the September prototype and October classic app have no committed UI screenshots. The 2.0 source has never been compiled or captured. The 1.5 captures also show known issues: floating tab-bar overlap, Accessibility XXXL sign-in hyphenation and one device size only. Do not use them as App Store screenshots.

## The story in four paragraphs

1. **Prototype (Sep 5–Oct 5, 2026) — `FTC-wildcircuits/FTC-2026-2027`.** The app starts as a SwiftUI test project with SwiftData models, scouting, tasks, notebook, ideas, chat and Firebase sync. Two parallel HIG/desktop branches add refresh work, Xcode 26 builds, iPad orientations and sideloading docs (122 main commits + 15 desktop + 9 HIG branch commits).
2. **Classic app (Oct 10, 2026) — `absingh-code/app`.** Firebase Authentication and Google Sign-In replace local password checks; rules become membership-gated; the embedded Gemini key moves to the Keychain; season events sync and a cloud wipe service ship (34 commits). A leaked Gemini API key found in upstream classic-app history was redacted when the archive was imported, so its archived tip is `277ea1d` (same tree as original upstream `8cbc0a1`). The upstream repo branches were also cleaned on 2026-12-16; delete that key in Google Cloud / AI Studio, because history cleanup does not revoke it. The cloud Gemini assistant is later retired.
3. **Native revamp (Oct 9–Dec 4, 2026) — `absingh-code/FTCTeamHub`.** A native rewrite grows through match-day, scouting, watchlist, practice, repairs, scrimmages, moderation, calendar, local MLX assistant, Beta 7–10 and an OLED/monochrome design system. CI run `47477616515` produces the verified unsigned 1.5 (10) IPA and 17 screenshots (49 commits).
4. **Team Hub 2.0 and this portfolio (Dec 15–16, 2026).** Operations (budget, ledger, procurement, part plan, meetings), coordinator-only `financeRecords` privacy, any-team creation/invites with workspace codes, Apple Sign-In and account deletion source work, Console UI, 160 edge-case tests (174 total), App Store readiness fixes, and the merge of all three repositories with preserved history.

Read the detailed version in [`portfolio/timeline.md`](portfolio/timeline.md) and [`portfolio/changelog.md`](portfolio/changelog.md).

## Repository structure

```text
.
├── README.md                  ← this portfolio landing page
├── index.html                 ← visual portfolio page (timeline + gallery)
├── App/ Core/ Features/ ...   ← Team Hub 2.0 source (newest app at root)
├── Resources/PrivacyInfo.xcprivacy
├── firebase/                  ← Firestore rules, indexes, emulator suites (174 tests)
├── docs/                      ← full app documentation + docs/app-store/
├── portfolio/                 ← timeline, changelog, commit ledger, screenshots, architecture
├── archive/
│   ├── ftc-2026-2027/         ← prototype snapshot (desktop branch tip a2996fa) with full history
│   ├── ftc-2026-2027-hig-revamp/ ← parallel HIG branch snapshot (06d072c)
│   └── app-v1/                ← classic app snapshot (277ea1d; redacted history, same tree as upstream 8cbc0a1)
├── release/                   ← verified 1.5 (10) unsigned IPAs, CI logs, checksums, manifests
├── scripts/                   ← configure-firebase, build/test, static audit, swift sanity, verify-ipa
├── project.yml                ← XcodeGen project (2.0 build 11)
└── Tests/ UITests/            ← Swift unit/UI tests (need macOS/Xcode)
```

The root is the newest native app so it can be opened directly on macOS. The archived repositories are read-only reference snapshots; XcodeGen does not scan them.

## Test on Mac tomorrow (2.0 checklist)

The full checklist is in [`docs/app-store/README.md`](docs/app-store/README.md) and build commands are in [`docs/release.md`](docs/release.md) and [`docs/signed-build.md`](docs/signed-build.md). Minimum path:

```bash
# 1. Supply Firebase configuration (gitignored)
cp /path/to/GoogleService-Info.plist Resources/GoogleService-Info.plist
python3 scripts/configure-firebase.py

# 2. Generate the Xcode project and run the test scheme
xcodegen generate
bash scripts/test-ios.sh

# 3. Open in Xcode, select the FTCTeamHub scheme, verify Sign in with Apple
#    capability + signing, then Archive → Distribute App.
open FTCTeamHub.xcodeproj
```

Before running on a device or submitting:

1. Deploy `firebase/firestore.rules` and `firebase/firestore.indexes.json` to a staging/production Firebase project.
2. Enable Google, Email/Password and Apple providers in Firebase Authentication (optional Phone). Configure the Apple Service ID/OAuth code flow for token revocation.
3. Enable Sign in with Apple capability on App ID `com.wildcircuits36611.teamhub` and regenerate the provisioning profile.
4. Run the live-account matrix: create team, invite + workspace code, 17-member team, multi-team isolation, finance denial for members/scouts/viewers, admin promotion, account deletion, offline member/coordinator behavior, QR scanner, film import, optional MLX download, VoiceOver/large text.
5. Capture 2.0 screenshots at accepted iPhone and iPad sizes.
6. Complete the App Store Connect record using [`docs/app-store/app-store-listing.md`](docs/app-store/app-store-listing.md) and [`docs/app-store/review-notes.md`](docs/app-store/review-notes.md), including a seeded reviewer account.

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

Expected: Swift structural check passes; static audit passes; emulator reports **174/174**. These are source-level checks, not an Xcode build or device test.

## What is verified and what is not

**Verified on this Windows host**

- Firestore/Auth emulator: **174/174 tests pass** (14 collaboration + 160 edge cases).
- `swift-sanity.py`: 66 Swift files, 236 top-level types, 24 SwiftData models, 49 views — delimiters, duplicate types, model schema and record wiring pass.
- `static-audit.py`: passes with 0 failures, including privacy manifest, export key, opaque 1024 RGB icon, rules markers, required docs, secret/forbidden-file scans and manifest match (78 files).
- Plists parse with Python `plistlib`; privacy manifest declares tracking off, 7 data types and required reasons `CA92.1` + `E174.1`.
- Local markdown/HTML links and asset paths checked after the merge; Git history checked with `git fsck`.

**Not verified (no macOS/Xcode/Apple/Firebase live access here)**

- Swift compile, SwiftUI rendering, XCTest/UI tests, archive, code signing or IPA export for 2.0.
- Real device/TestFlight installation, Google/Apple/email live sign-in, live Firestore/Storage, camera, film playback or MLX downloads.
- App Store screenshots for 2.0 or iPad; final App Store Connect metadata, privacy answers and App Review.
- App Check enforcement, deployed Firestore indexes (the emulator does not enforce composite indexes) and legacy finance migration on live data.

## Key security and privacy notes

- **Coordinator-only finance:** `admin` and `mentor` are the only roles allowed to read/write `financeRecords`. Non-coordinators never start that listener; local finance data is purged fail-closed; coordinator workspaces require an online role check; legacy finance kinds in `records` are skipped client-side. Pre-2.0 finance docs in `records` must be migrated (see `docs/migration.md` §6b) because Firestore cannot filter a collection `list` by kind.
- **No cloud AI in the current app:** optional Local Assistant runs on device (Apple Foundation Models or MLX Qwen 2.5 0.5B 4-bit). Archived classic app code contains historical Gemini work only under `archive/app-v1/`.
- **No tracking/ads/analytics SDKs; no in-app purchases.** Privacy policy, support and App Privacy answer drafts are in `docs/app-store/`.
- **Account deletion:** in-app deletion with reauthentication, sole-administrator handoff, invite cancellation, Firebase account deletion and local cleanup retry exists in source. Team-owned records and inactive display names remain as disclosed in the privacy policy.
- **Secrets:** root does not track `GoogleService-Info.plist`; CI injects it. No private keys or signing material found. Archived prototype/classic snapshots include their original public Firebase client plist from upstream; restrict old API keys if reused.

## Provenance and license

- Merged upstream repositories: `https://github.com/FTC-wildcircuits/FTC-2026-2027`, `https://github.com/absingh-code/app`, `https://github.com/absingh-code/FTCTeamHub`.
- Live repository: `https://github.com/absingh-code/ftc-engineering-portfolio` (branch `main`; 5 tags; Privacy Policy, Support and issue links verified HTTP 200 on 2026-12-16).
- No license file existed in the upstream repositories; no open-source license is granted by this merge. Add a license before redistributing source or archives.
- Team Hub is an independent FTC team project and is not affiliated with, sponsored by, or endorsed by FIRST. Public competition data comes from FTCScout; verify official results with FIRST.
