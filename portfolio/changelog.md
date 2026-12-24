# Detailed Changelog — Every Major Change and Addition

This document explains what changed, why it mattered, and where to find it. For the raw list of every commit, see [commit-history.md](commit-history.md). For dates and narrative, see [timeline.md](timeline.md).

---

## A. Early prototype foundation — Sep 5–12 (`FTC-2026-2027`)

### A1. App skeleton and dependency injection
- **Commits:** `9cd210f`, `508d27f`, `f53f23c`, `c927acb`
- Added the SwiftUI app entry point, dependency injection, initial models, and an FTCScout API client.
- **Why:** established the native architecture and public FTC data source before adding feature screens.

### A2. First feature modules
- **Commits:** `b1b01e8`, `5a863fe`, `2ba753e`, `74385d9`, `44e1f71`, `dc2a88a`
- Added Scouting (MVVM), Tasks, Engineering Notebook, Ideas with upvotes/comments, Activity log, and Live Data views.
- **Why:** covered the core daily work of an FTC team: scouting opponents, tracking tasks, documenting engineering work, collecting ideas, and viewing live data.

### A3. Local persistence and security baseline
- **Commits:** `7433fd8`, `2870fc0`, `d2c5055`, `8d64378`, `11d0f41`, `fffe8f1`
- Moved to SwiftData models, added tracked teams, Keychain session persistence, AuthenticationManager, and a Firebase sync service.
- **Why:** made the app usable across launches and prepared multi-device team sync.

### A4. Sync expansion
- **Commits:** `5d5ccf0`, `f2c13f2`, `5fad0d8`, `030ce31`, `dbe921f`, `660f07e`
- Synced tasks, notebook entries, test runs, battery records, checklist runs, inventory, and chat; added notebook PDF export.
- **Why:** made team records durable and shareable beyond one device.

### A5. Prototype finish on `main`
- **Commits:** `add56c5`, `843ecb3`, `917d5f3`, `4aa3c13`
- Completed notebook PDF export and sync updates, dashboard search, launch screen badge refresh, app icon rename, and reset-flow fixes.
- **Result:** 122 commits on `main`, ending at `4aa3c13` (Sep 12). Archived at `archive/ftc-2026-2027/`.

---

## B. Parallel HIG redesign branches — Sep 27–Oct 5

### B1. Experience revamp branch (`06d072c`, 9 unique commits)
- **Commits:** `9128129`, `fa2dbee`, `3739196`, `c452b60`, `71c8dfe`, `6b0d37e`, `b4acd95`, `c51b2cb`, `06d072c`
- Added a 2026–27 season experience, cloud-sync preference and local-record backfill, event readiness checklists, dark-mode and sign-in polish, native credential flow, iOS build fixes, public Firebase config documentation, and sideload release notes.
- **Result:** preserved as `archive/ftc-2026-2027-hig-revamp/` rather than merged into the main prototype, because the native revamp replaced this codebase.

### B2. Desktop snapshot branch (`a2996fa`, 15 unique commits)
- **Commits:** `34febbf`, `964fbb8`, `b532bcf`, `f1df365`, `48eb81f`, `98bd79d`, `7079573`, `38daa13`, `242cb51`, `f2da856`, `bda85be`, `827af67`, `a533ffb`, `441fc92`, `a2996fa`
- Snapshot for an IPA build, refreshed the visual system, polished navigation and reliability, applied native HIG design and data-safety changes, fixed Swift compile/accessibility/toolbar issues, added all iPad interface orientations, verified Xcode 26 simulator builds, and removed metadata warnings.
- **Result:** the latest prototype state, archived at `archive/ftc-2026-2027/`.

---

## C. Classic app continuation — Oct 10 (`absingh-code/app`, 34 commits)

> **Redacted history note:** commit IDs in this section are the sanitized IDs stored in this repository (`8cbc0a1` → `277ea1d`). Upstream commits `6451ab9`..`eceb86f` embedded a Gemini API key; the key is replaced with `REDACTED_GEMINI_API_KEY` in the archived history, so commits from `6451ab9` onward have new IDs. The upstream tip tree is unchanged. The upstream repo branches were later rewritten and force-pushed to the same sanitized history (`277ea1d` / `c517288`). The key was verified invalid on 2026-12-17 (HTTP 401 from the Gemini API). See `archive/README.md`.

### C1. Firebase Authentication and Google Sign-In
- **Commits:** `2e4ae57`, `10b08d2`, `429612d`, `c517288`, `c19127d`, `ce57a79`, `dad0aa8`
- Replaced local password checks with Firebase Authentication, added Google Sign-In UI and callback handling, configured OAuth client IDs, merged the security PR, and fixed the client ID mismatch.
- **Why:** provided real account identity for team collaboration instead of local credential storage.

### C2. Security hardening
- **Commits:** `38d6965`, `f3ee677`, `fb9fdaf`, `5f31912`, `32d7301`, `8e3bc24`, `05ed4dc`, `d5d070e`
- Added membership-gated Firestore rules, stopped syncing password hashes and legacy roster credentials, tightened profile schema and rules, and moved the Gemini API key from source code into the device Keychain.
- **Why:** removed credentials and embedded cloud API keys from repository source.

### C3. Gemini rulebook assistant (historical)
- **Commits:** `45e010a`, `4da0966`, `c7e2354`, `fe695a3`, `1cf8bf0`
- Added Rulebook Q&A, Gemini branding, modern API headers, dual auth and richer HTTP errors.
- **Superseded:** the native app removed the cloud AI provider and ships only the on-device Local Assistant. See `docs/assistant.md`.

### C4. Fresh store, season events and cloud wipe
- **Commits:** `2503894`, `7e471ad`, `e736735`, `0a53b72`, `df17f0d`, `4825814`, `258df87`, `33eed75`, `277ea1d`
- Added a fresh data store, a 2026–27 season schedule, floating FTC AI entry point, Firestore `seasonEvents` sync, and a one-time local/cloud wipe service that preserves users/teamMembers.
- **Result:** 34 commits ending at `277ea1d`; archived at `archive/app-v1/`.

---

## D. Native SwiftUI revamp — Oct 9–Nov 24 (`absingh-code/FTCTeamHub`)

### D1. Start of native rewrite
- **Commit:** `c9c98b1` (Oct 9) Initial full native revamp.
- **Why:** rebuild the app with a native SwiftUI architecture instead of continuing the classic screens.

### D2. Build and core workspace
- **Commits:** `0f9377b`, `aea2e37`, `fb43cd1`, `cc7aaf1`, `9aa2fce`
- Added reproducible unsigned IPA packaging and GitHub Actions; built the Wild Circuits competition and team workspace; restored the app icon and simulator verification; fixed SwiftData timestamp initialization and comparison-row rank handling.

### D3. Firebase team collaboration
- **Commits:** `6ccbe33`, `99d2d05`, `ce0f721`, `f7dd5e9`, `84a2094`
- Connected the native workspace to Firebase team membership and shared records; added event scouting and stock history; preserved legacy exports; exercised the workspace against Firebase emulators on iOS 26.2.
- **Why:** proved that native views and Firestore rules worked together before adding more features.

---

## E. Match-day, team operations and safety — Nov 29

### E1. Match-day and accounts
- `572d0ba` Match-day dashboard and account-private watchlist.
- `1cba084` Email verification and 12-hour offline reopen for recently authorized workspaces.

### E2. Events, film and phone
- `579e522` Event packets, optional phone linking and local film workflows.
- `d8c498f` iOS 27 film path and practice-results smoke test.

### E3. Practice, repairs, scrimmages and shortlist
- `f709917` Practice trials, linked repairs and alliance shortlist.
- `f6b7ea5` Internal scrimmages and iOS build-check repairs.

### E4. Moderation and lifecycle
- `a95a17c` Scoped moderation, season handoff and release setup.
- `941f0aa` Offline preparation and scoped workspace restoration validation.
- `f7dd5e9` Native emulator harness exercises the Swift workspace against Firebase rules.

### E5. Accessibility, CI and identity fixes
- `3c281b9`, `396a40f`, `69fe158`, `ce45b4a`, `cdfd1d5`, `c53eb04`: emulator loopback policy, accessible sign-in, VoiceOver practice-count label, isolated revoked-scout fixture, readable large-text labels and Google button width.
- `d6b0e35`, `bff3be9`, `872052a`, `b19a45a`, `0ac35a8`: listener diagnostics, slower CI readiness, bounded Auth emulator retries, merge of PRs #4 and #5.
- `4f237a2`, `622cf4c`: aligned bundle identifier with the Wild Circuits Firebase registration (PR #6).

---

## F. Launch, calendar, assistant and MLX — Nov 30

- `a62761b`, `8bd7d63`: animated Wild Circuits launch view and branded cold launch.
- `d10a4aa`: restored inventory QR label generation and scanning.
- `8ae6697`: full-season event overview and shared team calendar.
- `96081b8`, `f3169ef`: local team-data answers, simplified workspace invitations, one-tap verified invite acceptance and upcoming competitions.
- `baaac26`: optional MLX on-device text inference, workspace search and inventory insights.
- `0ae735e`, `9b50d5c`, `ec88600`: MLX package resolution, documented `ChatSession` API and pinned MLX/MLXLM with noninteractive plugin builds.

---

## G. Beta 7–10 and 1.5 (10) release — Dec 1–4

### Beta 7 — `145aff2`
- Direct verified compact on-device model downloads, recovery controls and native launch polish.

### Beta 8 — `6c51817`
- Hardened verification transitions, cooldowns, camera permissions and regression tests.

### Beta 9 — `8a1f3b3`, `e3d8896`, `07d2d1a`
- OLED design system, robot readiness and CAD references, sprint board, pit battery logs, scout ergonomics, navigation smoke test and battery error-state fix.

### Beta 10 — `9d8f5af`, `bc05ca7`
- Native monochrome palette, evidence-linked alliance picklist, battery status, engineering quick log and Practice Lab smoke-test scrolling fix.

### 1.5 (10) release artifacts
- CI run `47477616515`: Xcode 27.1 primary unsigned IPA and Xcode 26.6 compatibility IPA, checksums, build logs, 17 simulator screenshots, emulator logs and IPA verification. See `release/README.md` and `docs/release-report.md`.
- **Known 1.5 capture gaps:** the 1.5 tab bar covered some rows in iOS 26, Accessibility XXXL sign-in hyphenated chips and pushed the Google card below the fold, and only one device size was captured. Team Hub 2.0 hides the sign-in chip row, removes the launch overlay, and adds bottom tab-bar clearance to Home, Hub and Robot Issue (Robot Issue is verified; Home and Hub still need a device check). See `docs/screenshots/README.md` and `docs/known-limitations.md`.

---

## H. Account lifecycle and Apple Sign-In — source work after 1.5

- Added official `SignInWithAppleButton`, hashed nonce generation, Apple authorization-code exchange, display-name capture and provider-aware reauthentication in `Core/Auth/AppleSignIn.swift` and `Core/Auth/AuthenticationViewModel.swift`.
- Added in-app `DeleteAccountView`: typed confirmation, successor selection for sole administrators, pending-invitation warning, reauthentication, Apple token revocation attempt, Firestore batch handoff, Firebase account deletion and durable local-cleanup retry journal.
- Added device/simulator Sign in with Apple entitlements, Firebase rules for `apple.com` claims, admin promotion, role-normalized self-departure, membership-index deletion, admin invite listing/cancellation and personal watchlist cleanup.
- Added docs: `docs/account-lifecycle.md`, `docs/signed-build.md`.
- **Status:** source complete; not in 1.5 IPA; needs signed build with Apple capability, Firebase Apple provider and live-account test.

---

## I. Team Hub 2.0 source — Dec 15–16 (`c1553ce`)

### I1. Operations workspace
- `Core/Data/OperationsModels.swift`, `Core/Data/OperationsMath.swift`, `Features/Operations/*`, `docs/operations.md`.
- Budget categories, USD integer-cent ledger entries, approvals/commitments, partial payments, purchase requests with request-linked received-expense action, part plan by robot revision with shortage cost, meetings with agenda/minutes/decisions/voluntary attendance/follow-up task.
- Role gating: Home/Hub show finance details only to administrators and mentors; other roles see part shortages, next meeting and a restricted-finance notice.

### I2. Coordinator-only finance privacy
- `firebase/firestore.rules`: `validApprover`, `financeKind`, `financeRecords` collection; finance kinds rejected in `records` create/update; direct non-coordinator `get` of legacy finance doc in `records` denied; workspace create requires atomic member/index via `getAfter`.
- `Core/Data/SharedWorkspace.swift`: separate finance listener only for coordinators; non-coordinators purge cached finance models/snapshot/pending writes fail-closed; skip legacy finance kinds in `records` projection; fix online state so cache-only snapshot from any required collection clears online; coordinator workspaces never reopen from 12-hour offline membership cache.
- `Core/Data/TeamPortability.swift`: exports both collections, deduplicates IDs and prefers `financeRecords`.
- `firebase/restore-workspace.mjs`: routes finance kinds to `financeRecords` and reads both collections.
- Docs: `docs/operations.md`, `docs/schema.md`, `docs/architecture.md`, `docs/migration.md` §6b, `docs/known-limitations.md`.

### I3. Any-team onboarding and roles
- `AuthenticationViewModel.createTeam` / `acceptInvite` / `workspaceCode`: any verified account creates a private workspace atomically and becomes first admin; existing IDs cannot be claimed.
- Invites support `member`, `scout`, `viewer`; email-bound acceptance with workspace code; admin can promote an active teammate to admin from Roster member screen (`SharedWorkspace.promote`).
- Onboarding/sign-in/launch copy neutralized for any FTC team; Wild Circuits-specific logo/website shown only for team 36611; Info.plist display name `Team Hub`.

### I4. Console UI refresh
- `Core/DesignSystem/Console.swift`, `Features/Today/TodayTabView.swift`, `Features/Team/TeamTabView.swift`, Operations screens.
- Compressed match block and real start time on Home, grouped Hub directory with team masthead, hairline/figure/rule editorial Operations screens.

### I5. Edge-case verification
- New `firebase/edge-cases.test.mjs`: 160 edge-case tests covering create-team atomicity and duplicate rejection, workspace codes, real Auth emulator Google sessions, 17-member teams, multi-team isolation, finance denial for member/scout/viewer/outsider, validation bounds, approver preservation, part plan/meeting roles and restore routing.
- Updated `firebase/workspace.test.mjs` (14 tests) and `firebase/package.json`; total **174/174 passing** in Firestore/Auth emulators. CI workflow updated.

### I6. App Store readiness (same 2.0 source commit)
- `Resources/PrivacyInfo.xcprivacy`: tracking disabled; seven linked data types for App Functionality (Name, Email, Phone, User ID, Other Financial Info, Emails/Text Messages, Other User Content); required-reason APIs UserDefaults `CA92.1` and Disk Space `E174.1`.
- `Resources/Info.plist`: `ITSAppUsesNonExemptEncryption = false`.
- Settings adds Privacy Policy, Support and issue tracker links.
- `docs/app-store/`: readiness audit against App Review Guidelines, privacy policy, support, listing draft, review notes.
- `scripts/static-audit.py`: checks privacy manifest, export key, icon opacity, new docs and 1.5-commit ancestry in newer history; excludes `archive/` and `portfolio/` from runtime scans.
- Manifest regenerated (`release/app-source-manifest.2.0.txt`) for 78 source files.
- **Verdict:** source prepared, **not ready to submit** until Mac build/signing/live tests/screenshots/App Store Connect work is done.

---

## J. Portfolio structure and merge — Dec 16

- Root remains the newest 2.0 app source.
- `archive/ftc-2026-2027/`, `archive/ftc-2026-2027-hig-revamp/`, `archive/app-v1/`: original repositories and branches merged with full histories.
- `portfolio/`: timeline, changelog, complete commit ledger, repository provenance, screenshot gallery, architecture summary, App Store summary and guide.
- `index.html`: self-contained visual portfolio page for GitHub Pages or local viewing.
- `docs/app-overview.md`: previous app README preserved.
- Root `README.md`: portfolio landing page with quick links and Mac test instructions.

---

## K. Onboarding edge cases, CI rerun and repository rename — Dec 20

- `Core/Auth/AuthenticationViewModel.swift`: `acceptInvite` validates the invite role, keeps an active member's existing role, refuses to switch to a different existing team, maps offline/expired/used invite failures, reloads memberships without auto-selecting an old team, and opens the newly joined team. `createTeam` enforces the 80-character limit on Unicode scalars and gives clearer connectivity, permission and generic errors. `isConnectivityFailure` centralizes offline detection for onboarding and membership refresh. `SharedWorkspace.swift` invite guidance says sign-in email.
- `Tests/FTCTeamHubTests.swift`: added a workspace-code normalization and validation unit test (20 unit tests total).
- `firebase/edge-cases.test.mjs`: added real Auth emulator email/password create-team, invite, join, unverified denial, no active-role downgrade, finance denial and revoke/re-invite/rejoin tests, plus a separate verified-email claims test for mixed-case invites (162 edge cases + 14 collaboration = 176/176 passing).
- `Features/Team/TeamTabView.swift`, `docs/app-store/*`, `README.md`, `index.html`, `portfolio/*`, `archive/README.md`: updated live links to the renamed repository `absingh-code/ftc-APP-Abhi` (Privacy Policy, Support and issue URLs verified HTTP 200 on 2026-12-20) and removed stale setup text.
- `scripts/static-audit.py`: checks that Settings and App Store docs use the live repository URL; thresholds raised to 20 unit, 2 native and 10 UI tests. Source manifest regenerated: 79 files.
- CI run `50586177643` on commit `bac18cc`: all four jobs pass; 20 unit + 2 native integration + 10 UI smoke tests and 176/176 emulator tests pass; both unsigned 2.0 (11) IPAs verified against `sha256.txt`, embedded plist, Google URL scheme, privacy manifest and export-compliance key.
- Verdict: still **not ready to submit** until paid Apple Developer signing, the Apple capability/provider, live device/account tests, submission screenshots and App Store Connect are complete.

---

## L. Direct onboarding tests, bespoke UI overhaul and full-stack sweep — Dec 21

### L1. Direct Swift tests for `createTeam` and `acceptInvite`
- New `Core/Auth/TeamOnboardingBackend.swift`: a narrow `TeamOnboardingBackend` protocol (signed-in user, verification state, create workspace, load invite, load member, join workspace, load memberships) plus `FirestoreTeamOnboardingBackend`, which keeps the exact atomic batch and server-read shape required by `createsWorkspace` and `acceptsInvite` in `firebase/firestore.rules`.
- `Core/Auth/AuthenticationViewModel.swift`: `createTeam`, `acceptInvite` and `refreshMemberships` now run through the seam. The app always uses the live Firestore implementation; `#if DEBUG installOnboardingForTesting(user:service:)` lets unit tests inject a fake. `requestedTeamID` records which team `open(_:)` selected so tests can prove onboarding opens the team it created or joined.
- New `Tests/TeamOnboardingTests.swift` (**15 tests**, 35 unit tests total): validation before any write; verified-session requirement; input normalization; admin member write; 80-scalar name; offline/duplicate/invalid-role/privilege-escalation/missing/expired invite paths; role-preserving re-accept for an active member with no write; rejoin of an inactive member with the new invite role; invite consumption and joined-team selection; refresh failure after a committed join; invite link parsing and persistence; pending invite clearing on create. A fake backend mirrors the invite consumption and member writes so no network is needed.
- `refreshMemberships` now waits briefly for an in-flight refresh instead of returning early, so a create or join that finishes during another membership check still loads the new team. The offline 12-hour membership cache is only read or written when a live Firestore backend exists.

### L2. Invite links preserved through sign-in
- `Resources/Info.plist` registers the `ftcteamhub` URL scheme (alongside the Google callback). `AuthenticationViewModel.inviteCode(from:)` accepts `ftcteamhub://join?code=<workspace code>` and `ftcteamhub://join/<workspace code>`, normalizes the code and rejects anything invalid.
- `handleInviteLink(_:)` stores a valid code in `pendingInviteCode` and a `PendingInvite` defaults record, so it survives sign-in, sign-up and app relaunches. `FTCTeamHubApp.onOpenURL` routes non-Google links to it. When a signed-in user opens a link, the workspace closes and Team Access opens. `MembershipView` waits for any membership check, fills the Join field and accepts automatically. A successful create or accept clears the pending code. Sign-in and Team Access show a small invite-ready note while a code is waiting.

### L3. Design system and brand mark
- `Core/DesignSystem/DS.swift` rebuilt: light "Editorial Stone & Alabaster" (`#F4F4F5` canvas, `#FFFFFF` cards, `#09090B` ink, `#71717A` muted, `#E4E4E7` hairlines) and dark "Tactile Obsidian" (`#0A0A0C` canvas, `#141416` cards, `#F4F4F5` ink, `#A1A1AA` muted, `#27272A` hairlines). `action`, `onAction` and `accent` are computed from the stored accent so a change re-themes the whole app.
- Curated accents: Signal Orange `#F26419` (default), Electric Cobalt `#2563EB`, Emerald and Obsidian/chalk monochrome, each with contrast-checked button text per appearance.
- New vector brand mark `HubMark: Shape` (two chamfered monoliths joined by a rising diagonal beam; reads as an architectural H and an upward step). `HubMarkView` draws it in ink at any size. `TeamIdentity`, the launch view and the sign-in/verify/onboarding headers use it; the old image asset is no longer referenced by any Swift view.
- `scripts/make-app-icon.py` rasterizes the same polygon geometry into an opaque 1024×1024 RGB PNG with no alpha or `tRNS` chunk and writes both the app icon and the `TeamHubMark` launch image, so the static launch screen, icon and in-app mark match. No third-party imaging library is needed.
- New components: `HubPressStyle`, `HubSecondaryAction`, `HubSegmentedPill` (sliding selected segment, hairline track), `HubCopyPill` (one-tap copy that morphs to "Copied ✓" with success haptics), `HubToast`, `HubInputField` (hairline field with accent focus ring and red error ring). `HubSurface` moved to 20-point padding, 22-point corners and a 1px hairline border. `ConsoleStatus` is now a pill; `MatchClock` honors the 12h/24h clock preference.

### L4. Personalization studio and rebuilt screens
- New `Features/Team/AppearanceStudioView.swift` (Settings → Appearance): live preview card, segmented Surface (System/Light/Dark), four accent swatches, segmented Clock (12-hour/24-hour). Choices persist in `UserDefaults` via `@AppStorage` (`appearance`, `accentChoice`, `clock24Hour`) and apply immediately. They are device-local; see limitations.
- `Core/Auth/AuthenticationView.swift` rebuilt: one primary "Continue with Email" action, Apple and Google below a hairline divider, custom email sheet with focus/error rings, restyled verify-email screen, and a new `MembershipView` with a Join/Create segmented pill that swaps the form in place. Inline validation replaces error alerts. Create shows name, number and workspace code with copy/new-code pills; Join shows one code field and one primary Accept button; submit buttons disable with a spinner to block double submission; existing teams list first; auto-join handles pending invite links.
- `Features/Team/TeamTabView.swift`: Hub masthead card with the mark, compressed team name, role/sync pills, workspace code with copy pill and FIRST profile link; one primary "Invite a Teammate" button for coordinators; grouped sections restyled with hairline rows. The invite sheet was rebuilt with an inline-validated email field, role pill, success card, copy pill, share text carrying the invite link, and a toast. Settings adds the Appearance entry and keeps the live Privacy, Support and issue links.
- `Features/Today/TodayTabView.swift` rebuilt for focus: next-match hero with the single "Open Match" action, three quick action tiles (Scout, Report a Robot Issue, Add a Task), today's critical issues and due tasks, Operations summary, and a collapsed "More for today" disclosure holding competitions, calendar, team events, inventory alerts, tools and readiness metrics. All existing destinations stay reachable; `TaskRow` is kept.
- `App/FTCTeamHubApp.swift` and `App/WildCircuitsLaunchView.swift` use the computed accent, route invite links and draw the new mark.

### L5. Full-stack sweep
- Searched the shipping source for `TODO`, `FIXME`, `HACK` and `XXX`: no unfinished markers in the app target, tests, scripts or rules.
- No Firestore rules, indexes, schemas or data paths changed; the emulator suites remain at **176/176**.
- Fixed the membership-refresh race noted above, and moved onboarding onto the testable seam without changing production reads or writes.
- CI on commit `b8b7781` found one compile error: the Hub invite sheet passed an optional workspace to `InviteView`. Fixed in `f40fc85` by unwrapping inside the sheet.
- CI on `f40fc85` then found two real regressions: replacing the Hub list's `NavigationLink(value: HubArea.…)` rows with destination-based links broke Home's `HubArea` deep links and caused a SwiftData update loop when pushing Robot Issues or Readiness from Pit (the simulator hung and two UI tests timed out). `94138ae` restores the value links and adds a static-audit guard ("Hub keeps value-based Work and Pit navigation"). The same commit splits the invite guard so an active invitation with a missing role reports the invalid-invitation message instead of the no-active-invitation message (matching the direct test).
- `scripts/static-audit.py` now requires the onboarding backend seam, the direct onboarding tests (15 tests, 35 unit total), the `ftcteamhub` URL scheme, the `HubMark` vector and absence of the old logo asset in views, the stone/obsidian and accent tokens, the personalized studio and the icon generator. The source manifest was regenerated for 81 files.
- Swift structural check: 68 Swift files, 253 top-level types, 24 SwiftData models, 51 views.

### L6. Status
- CI run `50719521411` on commit `94138ae` passes all four jobs: 37 unit-bundle tests (20 general + 2 native integration + 15 direct onboarding) and 10 UI smoke tests pass, 176/176 emulator tests pass, and both unsigned 2.0 (11) IPAs are built (`FTCTeamHub-unsigned-ipa`, `FTCTeamHub-xcode27-unsigned-ipa`). No Firestore rules, indexes or schemas changed.
- The 17 screenshots in `docs/screenshots/` were refreshed from run `50719521411` (commit `94138ae`, iPhone 17 Pro, iOS 26.2) and now show the redesign for Home (light/dark), sign-in (light and Accessibility XXXL), verify-email, Settings, tasks, scouting, profile, chat, practice, readiness, Robot Issue, engineering sprint and watchlist. Hub, Team Access (Join/Create), the invite sheet, the Appearance studio, the other accents, iPad and device views are still not captured.
- App Store verdict is unchanged: **not ready to submit** until paid Apple Developer signing, the Apple capability/provider, live device/account tests, submission screenshots and App Store Connect are complete.

### L7. Audit hardening and custom Google buttons — Dec 21
- An independent audit of the Dec 21 work found real gaps, fixed in `7e19bca`: a pending invite survived sign-out and could be inherited by the next account on the device (now cleared on sign-out, with a **Remove invite** action in Team Access); segmented pill, copy pill and link rows were 40 points (now 44); Hub showed "Invite a Teammate" twice (now one primary action); the workspace copy pill overrode its dynamic accessibility label; unused accent `@AppStorage` in the app shell and an unused icon-script constant were removed.
- `1f13ce7` replaces the stock `GoogleSignInButton` rectangles on sign-in and account deletion with a four-color vector `GoogleGlyph` drawn in `Path`, placed inside `HubSecondaryAction` (52-point headline variant on sign-in, standard hairline button on account deletion), so Google matches the Email and Apple actions in light and dark. App views no longer import `GoogleSignInSwift`; the pinned SDK package stays for the Google Sign-In flow.
- `24defaa` closes a remaining leak from the follow-up audit: `deleteAccount` now calls `clearPendingInvite()` before `reset()`, so a deleted account's pending invite cannot reach the next account on the device. It also moves the Google button label into a shared `GoogleButtonLabel` view beside `GoogleGlyph`.
- CI runs `50724122806` on commit `7e19bca`, `50727267493` on commit `1f13ce7` and `50730950585` on commit `24defaa` all pass all four jobs: 37 unit-bundle tests (20 general + 2 native integration + 15 direct onboarding) and 10 UI smoke tests pass, 176/176 emulator tests pass, and both unsigned 2.0 (11) IPAs are built. No Firestore rules, indexes or schemas changed.
- The 17 screenshots in `docs/screenshots/` were refreshed from run `50730950585` (`24defaa`); sign-in now shows the vector Google button. Hub, Team Access (Join/Create), the invite sheet, the Appearance studio, the other accents, iPad and device views are still not captured. App Store verdict stays **not ready to submit**.

### L8. Hub, Team Access, invite sheet and Appearance studio captures — Dec 21
- Two new UI smoke tests in `UITests/WorkspaceSmokeTests.swift` (12 total) capture six more screens: `Hub-dark`, `Invite-teammate-dark` and `Invite-ready-dark` in `testHubAndInviteSheet`, and `Team-access-join-light`, `Team-access-create-light` and `Appearance-cobalt-light` in `testTeamAccessAndAppearanceStudio`. Debug-only fixtures: `--ui-testing-workspace --ui-testing-invite` gives the fixture team the `admin` role and shows the Hub invite button; `--ui-testing-membership` opens Team Access with a fixture member; every `--ui-testing*` launch clears the stored `appearance`, `accentChoice` and `clock24Hour` values so captures stay deterministic. `InviteView` now takes `team`, `online` and a `sendInvite` closure instead of `SharedWorkspace`, so the fixture can exercise it; the Appearance live preview exposes the `studio-preview` accessibility identifier.
- `GoogleGlyph` is redrawn with the official four-color Google G geometry (four filled `Shape` paths in a 48-unit box: red `#EA4335`, blue `#4285F4`, yellow `#FBBC05`, green `#34A853`), replacing the earlier arc-ring mark; `GoogleButtonLabel` uses a 20-point icon.
- The first CI run (`50740519235`, commit `68dd0f5`) passed `firebase`, `ipa` and `film-ipa` but failed `testTeamAccessAndAppearanceStudio`. Its hierarchy and captures exposed three real problems, fixed in `5bf4193`: the Team Access pill had both "Join a Team" and "Create a Team" buttons labelled "Team access mode" (one container label hid both names); disabled primary and secondary actions still used the bright accent fill; and a 2-second "Invitation saved" toast covered the "Invitation ready" heading in the invite sheet. `5bf4193` removes the container label, adds `@Environment(\.isEnabled)` styling to `HubPrimaryAction` and `HubSecondaryAction`, and removes the toast and the now-unused `HubToast` component so the success card is the only confirmation.
- `static-audit.py` adds checks for the fixtures and capture names, the four-color Google G, disabled action styling and the single invite confirmation; manifest regenerated for 81 files.
- CI run `50837144500` on commit `5bf4193` passes all four jobs (attempts 1 and 2 lost the `ipa` job to GitHub macOS runner capacity; attempt 3 ran it and passed): 37 unit-bundle tests (20 general + 2 native integration + 15 direct onboarding) and 12 UI smoke tests pass, 176/176 emulator tests pass, and both unsigned 2.0 (11) IPAs are built. No Firestore rules, indexes or schemas changed. Swift structural check: 68 files, 255 top-level types, 24 models, 51 views.
- The 23 screenshots in `docs/screenshots/` were refreshed from run `50837144500` (`5bf4193`): 17 refreshed and 6 new (Hub, invite sheet x2, Team Access Join/Create, Appearance studio with Cobalt and 24-hour clock). Still not captured: dark studio, Emerald/Obsidian accents, other surface modes, Operations, account deletion, live sign-in, iPad, compact or device views. App Store verdict stays **not ready to submit**.

### L9. Split UI tests, Clock control above the tab bar, design pass and Home pull-to-refresh — Dec 21
- `UITests/WorkspaceSmokeTests.swift` splits `testTeamAccessAndAppearanceStudio` into `testTeamAccessJoinAndCreate` (Join capture, tap Create a Team, check the segment is selected, Create capture) and `testAppearanceStudio` (13 UI smoke tests total). After selecting Cobalt and 24-hour, `testAppearanceStudio` drags the studio scroll view until the Clock control sits at least 12 points above the floating tab bar, its detail line is hittable and the Cobalt swatch is still on screen, asserts `clock.frame.maxY <= bar.frame.minY`, and captures `Appearance-cobalt-light`.
- `Features/Team/AppearanceStudioView.swift` gains `.floatingTabBarClearance()` and loses its three `.animation(.easeOut(duration: 0.2), value:)` modifiers, so surface, accent and clock changes apply instantly. Copy is shorter: the accent detail reads "Cobalt #2563EB. Themes buttons, links and selected states. Button text keeps contrast." and the surface details read "Stone canvas, white cards and dark ink.", "Charcoal canvas, graphite cards and light ink." and "Follows the device appearance."
- `Core/Auth/AuthenticationView.swift` drops the "One calm workspace for your FTC team." opener; the hero is now "Plan the build, run the match and keep every record in one place." `Core/DesignSystem/DS.swift` renames the Cobalt detail from "Electric Cobalt #2563EB" to "Cobalt #2563EB".
- `App/WildCircuitsLaunchView.swift` is static: the unused launch view no longer keeps a `revealed` state or a 0.45-second ease-out entrance. `Features/Today/TodayTabView.swift` adds `.refreshable { await competition.refreshAll() }`; `Features/Competition/CompetitionWorkspace.swift` adds `refreshAll()`, which calls `loadEvents(refresh: true)` and `loadSelected(refresh: true)` so pull-to-refresh bypasses the on-disk cache and overwrites it with fresh data.
- `scripts/static-audit.py` requires at least 13 UI tests and adds checks for the split test names (with `tabBars.firstMatch` and studio tab-bar clearance), the absence of `LinearGradient`, `RadialGradient`, `AngularGradient`, `sparkles`, `.shadow(`, `Color.purple` and `Color.cyan` in app views, and the Home refresh path. No Firestore rules, indexes or schemas changed. Manifest regenerated for 81 files.
- CI run `50910349742` on commit `5e1e9c5` passes all four jobs on attempt 1: 37 unit-bundle tests (20 general + 2 native integration + 15 direct onboarding), 13 UI smoke tests (including `testAppearanceStudio` and `testTeamAccessJoinAndCreate`), 176/176 emulator tests, and both unsigned 2.0 (11) IPAs. Swift structural check: 68 files, 255 top-level types, 24 models, 51 views.
- The 23 screenshots in `docs/screenshots/` were refreshed from run `50910349742` (`5e1e9c5`). `Appearance-cobalt-light.png` now shows the Clock control, its selected 24-hour pill and the Cobalt swatch above the floating tab bar. Still not captured: dark studio, Emerald/Obsidian accents, other surface modes, Operations, account deletion, live sign-in, iPad, compact or device views. App Store verdict stays **not ready to submit**.

### L10. Home loading skeleton, schedule Retry and one refresh path — Dec 21
- Following the audit, the next-match card in `Features/Today/TodayTabView.swift` shows a redacted placeholder skeleton while events load and a `DataNotice` titled "Schedule unavailable" with a Retry action (calling `competition.refreshAll()`) when `competition.eventError` is set and no cached match is available; the empty "No upcoming match" state stays for a successful empty feed.
- `CompetitionWorkspace.refreshAll()` is the single refresh path: `refreshIfStale()` routes to it when events or detail are stale, and `CompetitionTabView` pull-to-refresh calls it too. The workspace init accepts an injectable `FTCScoutAPIClient` (default `.shared`). `Tests/FTCTeamHubTests.swift` adds `testRefreshAllBypassesCacheAndPublishesFreshEvents`, which loads a stubbed events feed, refreshes with a changed body and asserts the new feed and selection are published (38 unit-bundle tests: 21 general + 2 native integration + 15 direct onboarding).
- `UITests/WorkspaceSmokeTests.swift` now asserts the floating tab bar exists before `clock.frame.maxY <= bar.frame.minY`, so the studio capture check cannot pass silently. `scripts/static-audit.py` adds checks for the studio drag/assert and for the Home loading skeleton and error Retry, and requires the unified refresh path. Manifest regenerated for 81 files.
- CI run `50932046680` on commit `19e5d12` passes all four jobs: 38 unit-bundle tests, 13 UI smoke tests, 176/176 emulator tests and both unsigned 2.0 (11) IPAs. No captured screen changed, so the 23 screenshots in `docs/screenshots/` remain the run `50910349742` (`5e1e9c5`) set. App Store verdict stays **not ready to submit**.

## M. Obsidian & Titanium launch pass — Dec 23
- `App/WildCircuitsLaunchView.swift` becomes the launch splash: a full-bleed obsidian field (`#07070A`), a soft radial titanium sheen that fades to black before the edges, and `FrostedOrbView(diameter: 84)` at the exact center with no text. The orb is drawn in code: radial glass-body gradient, top-leading highlight and shading, soft elliptical specular, small core glint, lower-right bounce light, directional rim stroke and a soft halo (blur, gradient and glow are allowed only in this file).
- `Resources/Info.plist` reduces `UILaunchScreen` to `UIColorName = LaunchBackground`, which removes the launch image that stretched the logo across the whole display. `TeamHubMark.imageset` is deleted and `LaunchBackground.colorset` is obsidian `#07070A` in both appearances.
- `App/ContentView.swift` shows the splash while the session restores, settles the orb over 0.65 s (Reduce Motion shows it at rest), holds for at least 1.2 s, then crossfades into the first screen over 0.6 s. Root auth and workspace stages crossfade over 0.28 s (`easeInOut`) keyed on a stable stage key; UI-test launches skip the splash and all root motion. `--ui-testing-splash` holds the splash at rest for 8 s so the new `testLaunchSplash` UI test can capture `Launch-splash-dark`. The old "Restoring session" `ProgressView` is removed.
- `Core/DesignSystem/DS.swift` moves to the Alabaster & Titanium light palette (canvas `#F5F5F7`, raised `#ECECF0`, hairline `#E3E3E8`, ink `#0B0B0F`, muted `#6E6E78`) and the Obsidian & Titanium dark palette (canvas `#07070A`, surface `#111114`, raised `#1A1A1F`, hairline `#24242B`, ink `#F5F5F7`, muted `#9A9AA4`). `AccentChoice.selected` now defaults to `.mono` (Obsidian); `AppearanceStudioView` and `AccountSettingsView` share that default, the studio preview and surface copy use the new values, and `AccentColor.colorset` matches the ink tones.
- `HubMark` is redrawn slimmer in a 64-unit box: left monolith `(14,15)-(20,9)-(20,55)-(14,55)`, right monolith `(44,9)-(50,9)-(50,49)-(44,55)`, rising bridge `(20,38)-(44,23)-(44,29)-(20,44)`. `scripts/make-app-icon.py` draws the new opaque 1024 RGB icon: alabaster mark at 46% scale over an obsidian field with a top-centered titanium sheen (`#14151B` to `#060609`).
- Motion polish: press feedback eases to scale 0.975 and opacity 0.9 over 0.18 s; segmented pills slide with `.snappy(duration: 0.26)`; Home quick-action tiles use `DS.Radius.row` (22 pt) like the cards.
- `scripts/static-audit.py` adds checks for the obsidian launch config and color, the text-free orb splash, the splash handoff and UI-test skip, the new palette tokens and `.mono` default, launch-only gradients, tilt-free press feedback, `testLaunchSplash` and the 24-screenshot set; the source manifest was regenerated for 79 files (the old mark image set is gone, no Swift file added or removed).
- CI run `51236013009` on commit `07595fb`: `firebase` (176/176 emulator), `ipa` and `film-ipa` passed; the `simulator` job was cancelled twice while GitHub waited for a macOS runner (capacity), then passed on the third attempt with **38 unit-bundle tests** (21 general + 2 native integration + 15 direct onboarding), **14 UI smoke tests** (including `testLaunchSplash`) and `** TEST SUCCEEDED **`. Both downloaded unsigned 2.0 (11) IPAs passed `verify-ipa.py`; the built Info.plist carries only `UIColorName = LaunchBackground`.
- The 24 captures in `docs/screenshots/` were refreshed from run `51236013009` (`07595fb`); `launch-splash-dark.png` is new and shows the obsidian field and frosted orb at rest. Still not captured: the splash in motion, dark studio, System surface mode, Signal and Emerald accents, Operations, account deletion, live sign-in, iPad, compact or device views. No Firestore rules, indexes or schemas changed. App Store verdict stays **not ready to submit**.

## N. Signed App Store release and TestFlight upload — Dec 24
- `scripts/build-app-store-ipa.sh` archives unsigned (XcodeGen writes a development signing identity, so automatic signing asked for an iOS App Development profile and the team has no registered devices), ad-hoc signs embedded frameworks and the app with `scripts/Device.entitlements`, cloud-signs the App Store IPA at `xcodebuild -exportArchive` (`Apple Distribution`, `signingCertificate` in `scripts/ExportOptions.app-store.plist.example`) with the App Store Connect API key, verifies the result (`codesign --verify --deep --strict`, `codesign -dvv`, `Authority=Apple Distribution`, `TeamIdentifier`, `com.apple.developer.applesignin`, embedded profile, `verify-ipa.py --signed`), then uploads with `destination = upload`. `static-audit.py` checks the script tokens, export template and verify mode.
- Run `51493182234` (run 1, commit `637609b`): attempt 1 cancelled in the macOS runner queue; attempt 2 failed in `xcodebuild archive` on the development-profile request (artifact `FTCTeamHub-app-store-1`, no IPA).
- Run `51498210424` (run 2, build 12, commit `f279b68`): archive and export succeeded; the artifact `FTCTeamHub-app-store-2` holds a valid signed IPA, but the job stopped at the `Authority=` grep because `codesign -dv` prints no certificate chain on macOS 26.6, before upload.
- Run `51501641803` (run 3, build 13, commit `7323020`, `codesign -dvv`): **success**; uploaded `FTCTeamHub-2.0-13-app-store.ipa` (31,292,015 bytes, SHA-256 `6ee88559fca23c6f22a91daee6d225f0b842c22e410e9f698107b26921599349`) to App Store Connect. Artifact `FTCTeamHub-app-store-3` holds the IPA, logs, `release.txt`, `sha256.txt`, `commit.txt`, `ipa-codesign.txt`, `ipa-nested-codesign.txt`, `ipa-entitlements.plist` and `ipa-verification.txt` (29 checks PASS). The upload log warns that five framework dSYMs were missing and that Apple requires the iOS 27 SDK from April 2027. No app source, rules, indexes or schemas changed. Verdict stays **not ready to submit** until TestFlight device testing, the Firebase Apple provider, screenshot upload, listing and App Review are done.

