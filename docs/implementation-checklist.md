# Master Specification — Requirement Traceability

Source: `FTC-Team-Hub-2.0-ULTIMATE-MASTER-PROMPT.txt` (185,153 bytes, sections 1–57).
Source tree: Wild Circuits Team Hub 2.0 (11). CI run `50586177643` (commit `bac18cc`) passed all four jobs and built two verified unsigned 2.0 (11) IPAs with 20 unit + 2 native integration + 10 UI tests and 176/176 emulator tests. The December 21 overhaul (commit `b8b7781`) adds a `TeamOnboardingBackend` seam and 15 direct Swift tests for `createTeam`/`acceptInvite` (35 unit tests total), invite links preserved through sign-in, the `HubMark` vector logo and regenerated app icon/launch image, light/dark design tokens, curated accents, the Appearance studio, and rebuilt sign-in, Team Access, Home and Hub screens. No Firestore rules, indexes or schemas changed. CI run `50932046680` on commit `19e5d12` passes all four jobs with 38 unit-bundle tests (21 general + 2 native integration + 15 direct onboarding), 14 UI tests (Dec 23 run) and 176/176 emulator tests; both unsigned 2.0 (11) IPAs are built and the 23 simulator captures were refreshed from run `50910349742` (`5e1e9c5`), including Hub, the invite sheet, Team Access Join/Create and the Appearance studio with the Cobalt accent and the Clock control and selected 24-hour pill above the floating tab bar. `5e1e9c5` splits the Team Access and studio UI tests, trims the sign-in hero and studio copy, applies studio changes instantly, makes the launch view static and adds Home pull-to-refresh through `CompetitionWorkspace.refreshAll()`. `19e5d12` adds the Home next-match loading skeleton and Schedule unavailable Retry, makes `refreshAll()` the single refresh path, adds `testRefreshAllBypassesCacheAndPublishesFreshEvents` and asserts the floating tab bar exists in the studio UI test. On Dec 23, commit `07595fb` (CI run `51236013009`) replaces the stretched launch image with a full-bleed obsidian launch splash and a code-drawn text-free frosted orb, redraws `HubMark` slimmer with a new opaque icon, moves to the Alabaster/Obsidian & Titanium palettes with monochrome Obsidian as the default accent, and adds smoother press, segment and root transitions. All four jobs pass with 38 unit-bundle tests, 14 UI smoke tests (including `testLaunchSplash`), 176/176 emulator tests and two verified unsigned 2.0 (11) IPAs; the 24 captures were refreshed from that run. The files in `release/` are the 1.5 (10) archives from `bc05ca7`. The live backend `wild-circuits-team-hub` is provisioned and REST smoke-tested.

**Status key**

- **Verified** — evidence exists in this package: a successful archive, a test log, a binary check, or a live endpoint response.
- **Implemented** — the flow exists in shipping source and is covered by unit/UI/rules tests where applicable, but was not exercised on hardware or a live account.
- **Partial** — the core flow exists; named sub-requirements are absent or unverified.
- **Deferred** — not present in this build.
- **Blocked** — requires a device, credential, asset, or account that was unavailable.
- **N/A** — not applicable to this release channel.

Nothing below is marked Verified on the strength of a view existing. Where a claim rests on code inspection only, it says so.

---

## Part I — Sections 1–25

### 1. Preserve the existing application

**Status: Partial**

- Preserved: Google sign-in, email/password, verified-email gate, roles, workspace membership, chat, announcements, tasks, notebook, ideas and votes, inventory and stock history, QR scanning, match/pit scouting, drafts, favorites/watchlist, calendar, settings, deep-link handling, offline outbox, and legacy SwiftData models.
- Preserved and improved: scouting submission, corrections, coverage, CSV export, alliance shortlist, event packet, practice lab, robot issues and readiness, film library, local assistant, scrimmages, season handoff.
- Intentionally removed: Gemini/cloud assistant. The brief makes the on-device assistant the sole AI surface.
- Not carried from `absingh-code/app`: scoring simulator, match timer, sponsors/expenses screens, `InsightsEngine`, live-data tab, and the older module-hub layouts. Their data is not auto-migrated.
- Evidence: `docs/source-inventory.md`, `docs/migration.md`, source manifest.

### 2. Visual references and native craft

**Status: Partial**

- Implemented: native navigation, SF Symbols, Dynamic Type, light/dark/system appearance, one team accent, tabular numerals, grouped forms, safe-area-aware layouts, 44-point minimum targets.
- Applied principles from Reminders, Messages, Apple Sports, and Apple data-entry guidance named in the brief.
- Not possible: pixel comparison. The two original screenshots and four December 5 reference images are not present in either repository or this workspace.
- Evidence: `docs/design-system.md`, 24 simulator captures.

### 3. Launch and first-run experience

**Status: Implemented (known deviation)**

- Static `UILaunchScreen` shows only the obsidian `LaunchBackground` color (`#07070A`); the old launch image is removed.
- In-app splash: full-bleed obsidian field, soft radial titanium sheen and a small code-drawn frosted-glass orb centered with no text; holds at least 1.2 s and crossfades into the app over 0.6 s (UI-test launches hold it still for the `testLaunchSplash` capture). Reduce Motion shows the orb at rest.
- **Deviation:** the splash holds for at least 1.2 seconds on every launch; this is a deliberate brand moment, not a network wait. See known limitations.
- First-run sign-in explains the team workspace, Google option, email option, and invitation path.

### 4. Event and match center

**Status: Implemented; provider verified live**

- Season selection, event discovery, followed events, event search, schedule, rankings, participating teams, results, match detail, alliance breakdowns, and official FIRST event link.
- Live check on 2026-12-06 confirmed FTCScout team, event, and match field names used by the decoder.
- Not integrated: FIRST FTC Events API (requires credentials and has use restrictions); data is labeled FTCScout.

### 5. Search, save, and compare

**Status: Implemented**

- Normalizes `FTC`, `#`, whitespace, and case for team-number search.
- Debounced search, result caching, personal watchlist with optimistic update and rollback, durable watchlist sync, team profile/history, side-by-side comparison.
- Unit tests cover normalization and cache behavior; UI smoke tests exercise the watchlist save/remove/undo path. Search is not clicked through in the UI suite.

### 6. Scouting workflows

**Status: Implemented**

- Match reports, pit reports, assignments, coverage gaps, autosaved drafts, review before submit, duplicate protection, corrections with revision checks, CSV export, legacy report access.
- Versioned schema (`schemaVersion` 1) for the 2026 game; typed template editor is not a generic admin builder.
- Evidence: rules tests for duplicate/invalid/unauthorized reports; unit tests; scouting screenshot.

### 7. Strategy and alliance selection

**Status: Partial**

- Implemented: ranked shortlist, preceding-order restore, role gates, revision checks, "Avoid" notes, match plan, linked issues.
- Missing: per-team rationale, ready/revisit/out-of-consideration statuses, backup board, dedicated debrief template, independent-scout adjudication screen.

### 8. Team Hub collaboration

**Status: Implemented**

- Tasks with assignment/priority/deadline, notebook templates and search, ideas with one vote per member, announcements with acknowledgement, chat with pagination and retry, roster/invitations, moderation/reporting, checklists, season handoff, workspace search, sync center.
- Missing: meeting agendas/attendance, document library, full admin console.
- Evidence: nine Firebase emulator tests including two independent authenticated clients.

### 9. Identity, email, and phone verification

**Status: Partial**

- Google sign-in through Firebase credential exchange; email/password with verification gate and password reset; optional phone linking with reCAPTCHA callback; invite acceptance; account switching; revocation handling.
- Additions compiled in the 2.0 CI build but not in the 1.5 IPAs or signed/live-tested: Sign in with Apple using a hashed nonce and the official button, provider-aware reauthentication, in-app account deletion with best-effort Apple token revocation, sole-administrator handoff, role-normalized departure, active-invite cancellation for unaided teams, membership-index and watchlist cleanup, and a local-cleanup retry journal.
- These additions are not in the delivered `1.5 (10)` IPAs. They need a new signed build, the Apple capability and Firebase provider, deployed rules, and live-account testing. See [`account-lifecycle.md`](account-lifecycle.md).
- Not exercised: live Google, live Apple, live verification email, live SMS, live deletion/handoff.

### 10. Offline and shared collaboration

**Status: Implemented**

- Memory-only Firestore cache; protected local snapshots; account/team/project-scoped projections; durable operation queue; record revisions; atomic inventory change + history; stable chat IDs; conflict pause with retry/discard; 12-hour offline membership grace after a confirmed lookup; sign-out/role change invalidates the snapshot.
- Evidence: unit test `NativeCollaborationTests` and emulator replay tests.

### 11. Verification and acceptance

**Status: Partial**

- Verified: archive, 14 app unit tests + 1 native integration test, 10 UI tests, 9 rules/collaboration tests, provider schema, binary metadata, unsigned state.
- Not verified: physical install, live accounts, camera, push, VoiceOver, MLX/Apple Intelligence, real scrimmage, venue network.

### 12. Final release deliverable

**Status: Verified for the unsigned channel**

- Real unsigned arm64 IPA, checksum, commit, version/build/bundle/min-OS/SDK, reproducible commands.
- Signed IPA: blocked (no identity/profile/macOS).

### 13. Reference use

**Status: Partial**

- Reference principles and named Apple guidance were applied as described in the brief.
- The brief's reference images were unavailable, so no exact visual match is claimed.
- No third-party code or asset was copied; the app icon is the team-owned asset.

### 14. Sign-in redesign

**Status: Implemented**

- Brand lockup, concise value statement, provider-native Google button, email path, invitation context, privacy note, error/retry states, light/dark and accessibility-size capture.
- Sign in with Apple and deletion entry points are implemented in source but are not in the shipped screenshots or IPA. The Apple button is present in a Firebase-configured build; the unsigned IPA cannot complete the flow because it cannot embed the entitlement. A signed build with the capability is required for the screenshot and live test.

### 15. Layout, margins, and content

**Status: Implemented**

- 20-point content insets, grouped surfaces, consistent type ramp, tabular match numbers, one accent, conservative color.
- Captures cover iPhone 17 Pro only; compact width, iPad layout, and landscape were not captured.
- Tab-bar clearance is added to Home, Hub and Robot Issue; the Robot Issue UI test verifies the History row above the tab bar. Home and Hub captures are at the top of scroll and need a device check.

### 16. Practice Lab

**Status: Partial**

- Sessions, trials, success count, median duration, robot revision linkage, failed-trial-to-issue link, readiness, battery log.
- Missing: A/B revision comparison, distributions, configurable metric definitions, sample-size confidence.

### 17. Match Day Brief

**Status: Implemented**

- Next match, event-local time, alliance/station, schedule packet, logistics, roles, readiness, critical issues, source and retrieval time, shareable text.
- Missing: PDF export and printed packet layout.

### 18. Judge-style review

**Status: Complete as an internal review**

- Ten-area scorecard with evidence in `docs/release-report.md`.
- Conservative scores; no claim of a judge score or 10/10.
- Critical defects found: none in executed build/tests; distribution blockers remain.

### 19. Scrimmage test

**Status: Not run (Blocked)**

- Scrimmage schedule, assignments, and internal scoring are implemented.
- No team members, field, devices, or footage were available for the usability test.

### 20. Match film

**Status: Partial**

- Local library, MOV/MP4/M4V import up to 250 MB/file and 1 GB/library, native player, saved timestamps, manual markers, practice/match association.
- On-device film review in the Xcode 27 build (iOS 27).
- Missing: shared team upload, cross-device playback, retention/expiry controls.

### 21. Local Assistant

**Status: Partial**

- Apple Foundation Models text path on iOS 26+; film-frame path on iOS 27; optional pinned Qwen2.5-0.5B MLX model with checksum; deterministic team/event facts without a model.
- No cloud AI, no API key, no network inference.
- Missing: rulebook retrieval/citations, evaluation set, device benchmarks.

### 22. Communication

**Status: Partial**

- Chat, announcements with acknowledgement, message reports, role-gated moderation with reported-message removal, scrimmage setup, share text.
- Missing: push/APNs registration, notification categories, quiet hours, richer rooms.

### 23. Handoff and portability

**Status: Implemented (not run on live data)**

- Season rollover preview, versioned JSON export with explicit exclusions, `firebase/restore-workspace.mjs` preview/apply with conflict reporting, legacy store export.
- No production migration was performed.

### 24. Color, splash, and references

**Status: Implemented**

- Alabaster & Titanium light palette (`#F5F5F7` canvas, white cards) and Obsidian & Titanium dark palette (`#07070A` canvas, `#111114` cards) with 1px hairlines; launch background is obsidian in both appearances; slim `HubMark` and matching opaque icon; monochrome Obsidian default accent with Signal, Cobalt and Emerald options in the Appearance studio.
- Full-bleed obsidian splash with a code-drawn frosted-glass orb and no text; verified at rest by the `testLaunchSplash` capture (`launch-splash-dark.png`).
- Exact reference matching: blocked by missing images; the splash follows the written brief (obsidian field, centered frosted orb, no text) rather than an image reference.

### 25. Release evidence

**Status: Partial**

- 24 real simulator captures (run `51236013009`, commit `07595fb`), test logs, the simulator screenshot manifest, binary verification of both unsigned 2.0 (11) IPAs, source manifest (79 files), and this documentation.
- Missing: physical-device captures, signed-install evidence, live-account captures, the splash transition in motion, reference side-by-sides.

---

## Part II — Sections 26–57

### 26. Product mandate and scope

**Status: Partial**

- Match-day, scouting, team collaboration, robot readiness, practice, film, local assistant, finance, procurement/part plan and meetings are implemented in 2.0 source.
- Full robot revision workspace, outreach, document library, rulebook library and PDF reports remain deferred. They are listed explicitly rather than represented by empty screens.
- No fake metrics: Operations totals come from typed records; no seeded production values.

### 27. Repository forensics and unification

**Status: Verified**

- Both repositories fetched with all branches; branch tips compared; strongest verified branch selected; `upgrade/teamhub-2-unified` created locally.
- No force-push; no remote mutation.
- Evidence: `docs/source-inventory.md`.

### 28. Information architecture and roles

**Status: Implemented**

- Five tabs: Home, Events, Scout, Teams, Hub; Hub directory for secondary tools.
- Role-aware actions for `admin`, `mentor`, `member`, `scout`, and `viewer`; `canCoordinate` is the admin/mentor capability. Finance/budget/purchase records are readable and writable only by coordinators in the separate `financeRecords` collection. Any verified account can create a new workspace and become its first admin; teammates join with an email-bound invitation plus workspace code. Server rules enforce membership, role and finance isolation.
- Missing: configurable role defaults and a full permission matrix screen.

### 29. Art direction

**Status: Implemented**

- Native iOS visual language, team identity, restrained blue accent, real data density, no decorative gradients or fake charts.
- Reference fidelity unverified (missing images).

### 30. Design tokens and components

**Status: Implemented**

- Central `DS` tokens for color, spacing, radius, typography, and control sizing; reusable `HubSurface`, `HubPrimaryAction`, `TeamIdentity`, `StatusLabel`, `DataNotice`, and `FormSaveError`. Stat tiles and section headers are composed per screen, not centralized.
- No standalone component gallery; verified through screens and captures.

### 31. Screen blueprints

**Status: Implemented (core set)**

- Sign-in, Home, Events, event detail, match detail, Scout, report form, Teams, team profile, compare, shortlist, Hub, tasks, notebook, ideas, inventory, issues, readiness, practice, film, assistant, chat, settings, sync.
- 2.0 adds Operations overview, Finance overview/editor/category editor, Procurement list/editor, Part plan list/editor and Meetings list/editor. Home and Hub were recomposed around the Console layer.
- Rulebook, document-library and PDF report screens do not exist. The 24 2.0 CI captures cover the launch splash, sign-in/verification, Home, Work, scouting, teams, chat, practice, robot issue, readiness, engineering sprint, settings, Hub, the invite sheet, Team Access Join/Create and the Appearance studio with Cobalt; Operations, coordinator finance, account deletion, real team creation, the dark studio, the Signal and Emerald accents and the remaining views have compiled but are not captured on a device.

### 32. Launch, authentication, and brand

**Status: Partial**

- Launch screen, branded overlay, Google/email/phone paths, verification, invites, roles, sign-out, legacy export.
- Built and compiled in the 2.0 CI build (unsigned): Sign in with Apple, provider-aware reauthentication, deletion, sole-administrator handoff, role-normalized departure, active-invite cancellation for an unaided administrator, own-invite cleanup, and a local-cleanup retry journal. Emulator-tested; not signed or live-tested.

### 33. Season and competition data engine

**Status: Implemented**

- Stable identity: team number, season start year, uppercase event code, match ID.
- Season rollover, event cache, match mapping, rankings, results, schedules, stale/failed states.
- Missing: FIRST API adapter; league metadata is partly inferred.

### 34. Performance and resilience

**Status: Partial**

- Implemented: request coalescing, caches with TTL/stale windows, retry/backoff, cancellation, offline packets, lazy lists, bounded chat pages, debounced search.
- Missing: measured p50/p95 startup/search/save/scroll on release hardware.

### 35. Data accuracy and trust

**Status: Implemented**

- Source labels, retrieval timestamps, missing-vs-zero separation, staleness badges, provider attribution, no invented live status, OPR labeled external.
- Missing: dedicated metric methodology sheet and independent scout adjudication.

### 36. Scouting 2.0

**Status: Partial**

- Versioned 2026 schema, match/pit reports, drafts, review, corrections, duplicate protection, coverage, export, assignments.
- Missing: generic typed template editor and per-observation confidence.

### 37. Robot workspace

**Status: Partial**

- Issues with ownership/resolution, readiness checklists, battery log, robot/CAD link card, engineering sprint, practice linkage.
- Missing: immutable robot revisions, subsystem/configuration records, port maps, design decisions, maintenance history.

### 38. Practice Pro

**Status: Partial**

- Sessions, trials, success/median, revision linkage, issue linkage.
- Missing: comparison, distributions, metric definitions, confidence.

### 39. Issues, maintenance, and readiness

**Status: Partial**

- Issue state machine, owners, linked matches, readiness runs, battery records.
- Missing: scheduled maintenance, parts consumption, service history.

### 40. Inventory, BOM, and procurement

**Status: Partial (2.0 source)**

- Inventory quantities, thresholds, locations, QR labels/scanning, atomic stock history, alerts.
- Added: purchase requests with draft/submitted/approved/ordered/received/canceled, coordinator approval, request-linked received-expense action, part plan by robot revision with shortage and estimated cost, request-from-shortage.
- Missing: reserved/available quantities, vendor records, purchase orders, receipts/partial delivery, BOM versions, bulk import. The part plan is a plan, not a reservation.

### 41. Finance

**Status: Implemented in 2.0 CI build; device/live UI untested**

- Budget categories, expense/income ledger, integer cents, approved commitments, partial payment, coordinator approval, CSV export, Home/Hub summaries.
- Tests: partial-payment summary, income, parsing and SharedRecord round trip in `FTCTeamHubTests`; finance ownership/approval, outsider reads/writes, approverless and paid-zero rejection, and tenant read isolation in the Firestore emulator suite.
- Missing: reimbursements, sponsors, fundraising, multi-currency, receipt storage, PDF reports, a separate finance role. See [`operations.md`](operations.md).

### 42. Tasks, meetings, and attendance

**Status: Implemented in 2.0 CI build; device/live UI untested**

- Tasks with assignment, priority, deadline, shared status.
- Added: meeting agenda, minutes, decisions, voluntary attendance, next-meeting panel, follow-up task, coordinator-only editing.
- Missing: recurring templates, minutes PDF, attendance policy configuration.

### 43. Notebook, portfolio, and awards

**Status: Partial**

- Notebook entries/templates/search; engineering sprint.
- Missing: portfolio export, awards tracker, judge-facing packet.

### 44. Outreach, sponsors, and team development

**Status: Deferred**

- No outreach events, partner records, volunteer roles, sponsor commitments, or development plans.

### 45. Multi-tenant Firebase architecture

**Status: Implemented with gaps**

- Tenant paths, verified-email membership, invite atomicity, role rules, revision checks, actor attribution, chat/moderation, stock history, season handoff.
- Missing: App Check, Storage rules (no shared storage), production indexes deployment verification, live migration.

### 46. Local Assistant, MLX-first

**Status: Partial**

- Apple Foundation Models first; optional MLX Qwen2.5-0.5B-Instruct 4-bit with pinned revision and SHA-256; download progress/cancel; no cloud fallback.
- Only one catalog model; no benchmark; no automatic model selection.

### 47. Rulebook knowledge base

**Status: Deferred**

- No official manual ingestion, versioned index, rule citations, or historical rule lookup.

### 48. MLX answer pipeline

**Status: Partial**

- Structured prompt, selected team/event facts, deterministic lookups, cancellation, download progress, and model-loaded state. Generation is non-streaming.
- Missing: retrieval, evidence IDs, citation validation, refusal calibration.

### 49. Assistant UX and evaluation

**Status: Partial**

- Clear on-device labeling, capability states, suggested prompts, film review with timestamps, no cloud disclosure.
- Missing: 80–120 question evaluation, latency/memory/thermal results, human review.

### 50. Global search, documents, and reports

**Status: Partial**

- Workspace search across records; team/event search; CSV scouting export; share text; legacy JSON.
- Missing: document library, PDF reports, unified search across rules/film/documents/finance.

### 51. Settings and administration

**Status: Partial**

- Account, appearance, assistant toggle, sync center, legacy export, sign out.
- Missing: notification categories/quiet hours, storage manager, privacy controls, diagnostics export, about/licenses, full admin.

### 52. Release architecture and security

**Status: Partial**

- Unsigned archive verified; secrets kept out of source; Firebase client config injected at build; rules tested; no destructive reset in shipping UI.
- Now verified: app privacy manifest (`Resources/PrivacyInfo.xcprivacy`), export-compliance key (`ITSAppUsesNonExemptEncryption = false`), privacy/support/listing docs, embedded live Firebase config in unsigned 2.0 CI IPAs, CI compile/unit/integration/UI tests, and a live REST smoke test for workspace creation and chat. Since then: paid Apple Developer membership is active, the App ID/App Store Connect key and secrets are set, and the signed workflow uploaded build 2.0 (13) to App Store Connect on 2026-12-24 (run `51501641803`, commit `7323020`, artifact `FTCTeamHub-app-store-3`; Apple Distribution, App Store profile, Sign in with Apple entitlement, `verify-ipa.py --signed` PASS). Still missing: Firebase Apple provider, App Check production setup, live interactive account/device matrix on TestFlight build 2.0 (13), uploading the submission App Store screenshots, the App Store Connect listing and App Review. Verdict: not ready to submit yet.

### 53. Acceptance gates

**Status: Partial**

- 1.5 evidence: compile, 14 app unit + 1 native integration, 10 UI smoke, 9 rules/collaboration, provider schema, binary checks, index JSON validation.
- 2.0 source evidence: `swift-sanity.py` structural checks; 176/176 Firebase emulator tests (14 collaboration + 162 edge cases: coordinator-only finance reads/writes, any-team creation and code-based invites, Google and email/password Auth emulator sessions, active-member role preservation, unverified denial, revoke/re-invite/rejoin, 17-member and multi-team isolation, finance validation bounds, part plan/meeting roles, restore routing); finance arithmetic and parsing unit tests in source; static audit and manifest.
- 2.0 CI evidence (run `50586177643`, commit `bac18cc`): all four jobs pass; 20 unit + 2 native integration + 10 UI smoke tests; two unsigned 2.0 (11) IPAs verified; live backend REST smoke test passed (cleaned up); 176/176 emulator tests.
- 2.0 redesign CI evidence (run `50932046680`, commit `19e5d12`): all four jobs pass; 38 unit-bundle tests (21 general + 2 native integration + 15 direct onboarding, including `testRefreshAllBypassesCacheAndPublishesFreshEvents`) + 13 UI smoke tests; 176/176 emulator tests; both unsigned 2.0 (11) IPAs uploaded; 23 simulator captures of the December 21 UI from run `50910349742` (including Hub, the invite sheet, Team Access Join/Create and the Appearance studio with Cobalt and the Clock control and selected 24-hour pill above the floating tab bar). Latest: run `51236013009` on commit `07595fb` (December 23 Obsidian & Titanium pass) passes all four jobs with 38 unit-bundle tests, 14 UI smoke tests and 176/176 emulator tests; both downloaded unsigned 2.0 (11) IPAs pass `verify-ipa.py`; the 24 simulator captures from that run (including the launch splash) are in `docs/screenshots/`.
- 2.0 signed upload (run `51501641803`, run 3, build 13, commit `7323020`, 2026-12-24): **success**; the workflow archived unsigned, cloud-signed at export, verified with `codesign -dvv` and `verify-ipa.py --signed` (29 checks PASS) and uploaded `FTCTeamHub-2.0-13-app-store.ipa` (SHA-256 `6ee88559fca23c6f22a91daee6d225f0b842c22e410e9f698107b26921599349`) to App Store Connect. Earlier run `51493182234` failed in `xcodebuild archive` on a development-profile request (fixed in `f279b68`), and run `51498210424` (build 12) exported a valid signed IPA but stopped at the `codesign -dv` authority check on macOS 26.6 (fixed in `7323020`).
- Still not run for 2.0: TestFlight build 2.0 (13) processing check and physical-device install, interactive live Google/Apple/email auth, account deletion, VoiceOver, camera, push, MLX on device, real scrimmage, reference comparison and iPad device testing.

### 54. Unsigned IPA delivery

**Status: Verified**

- Two real 1.5 IPAs in `release/`, both unsigned arm64 iOS device builds, with SHA-256, commit, version, build, bundle, min OS, SDK, and CI provenance.
- CI run `50586177643` also produced two unsigned 2.0 (11) IPAs as GitHub artifacts; both were downloaded and verified (bundle, version 2.0, build 11, embedded `wild-circuits-team-hub` plist, Google URL scheme, privacy manifest, export key, matching `sha256.txt`). They are unsigned and expire as artifacts.
- No IPA was invented or rebuilt from source on this host.

### 55. Vertical slices

**Status: Partial**

- End-to-end in 2.0 source: match day, scouting, watchlist, tasks, chat, issues/readiness, practice, film import, local assistant, finance, procurement, part plan, meetings.
- Not end-to-end: outreach, rulebook, document library, PDF reporting. No 2.0 slice has been run on a device.

### 56. Final handoff

**Status: Complete for this package**

- Artifacts, verification scripts, documentation, screenshots, provenance, limitations, and reproducible commands.
- Signed distribution and live operations remain with the team.

### 57. Product standard

**Status: Internal review only**

- The app is coherent, native, and honest about its data and AI. It is not claimed to be a finished commercial product: distribution, live-account, device, and several product areas remain incomplete.
