# Wild Circuits Team Hub 1.5 (10) — Unsigned iOS Release Report

> **2.0 status note (updated 2026-12-24):** the detailed report and both IPAs below describe 1.5 (10), commit `bc05ca7`, and remain the historical release evidence in `release/`. The working tree is now Team Hub 2.0 (11). GitHub Actions run `50586177643` (commit `bac18cc`) passes all four jobs, with 20 unit + 2 native integration + 10 UI smoke tests, 176/176 emulator tests and two unsigned 2.0 (11) IPAs verified with embedded `wild-circuits-team-hub` config, Google URL scheme, privacy manifest and export-compliance key. The repository is now `absingh-code/ftc-APP-Abhi`; live Privacy Policy, Support and issue URLs returned HTTP 200 on 2026-12-20. The shared backend `wild-circuits-team-hub` is live and passed a REST smoke test (test data deleted). The December 21 overhaul (commit `b8b7781`) adds 15 direct `createTeam`/`acceptInvite` tests (35 unit tests total), the `HubMark` logo and opaque app icon/launch image, the stone/obsidian design system, curated accents, the Appearance studio and rebuilt sign-in, Team Access, Home and Hub screens. CI run `50932046680` on commit `19e5d12` passes all four jobs with 38 unit-bundle tests (21 general + 2 native integration + 15 direct onboarding), 13 UI smoke tests, 176/176 emulator tests and both unsigned 2.0 (11) IPAs built; the 23 simulator captures were refreshed from run `50910349742` (`5e1e9c5`), including Hub, the invite sheet, Team Access Join/Create and the Appearance studio with Cobalt and the Clock control and selected 24-hour pill above the floating tab bar. `5e1e9c5` splits the Team Access and studio UI tests, trims the sign-in hero and studio copy, applies studio changes instantly, makes the launch view static and adds Home pull-to-refresh through `CompetitionWorkspace.refreshAll()`. `19e5d12` adds the Home loading skeleton and Schedule unavailable Retry, makes `refreshAll()` the single refresh path, adds `testRefreshAllBypassesCacheAndPublishesFreshEvents` and asserts the floating tab bar exists in the studio UI test. The dark studio, other accents, other surface modes, iPad and device views have not been captured or viewed yet. The paid Apple Developer membership is active, the App ID with Sign in with Apple, the App Store Connect Admin Team API key and the GitHub secrets are set, and the signed workflow uploaded Team Hub 2.0 (13) to App Store Connect on 2026-12-24 (run `51501641803`, commit `7323020`; artifact `FTCTeamHub-app-store-3`). The App Store readiness verdict is still **not ready to submit** because the Firebase Apple provider, TestFlight device and live-account tests of build 2.0 (13), the App Store Connect listing, the screenshot upload and App Review are incomplete. See [`app-store/README.md`](app-store/README.md), [`known-limitations.md`](known-limitations.md) and [`release.md`](release.md). Latest: CI run `51236013009` on commit `07595fb` (December 23 Obsidian & Titanium pass: obsidian launch splash with a code-drawn frosted orb, slim `HubMark`, cooler palette, monochrome Obsidian default, smoother transitions) passed all four jobs with 38 unit-bundle tests, 14 UI smoke tests and 176/176 emulator tests; both unsigned 2.0 (11) IPAs were downloaded and verified with `verify-ipa.py`; the 24 captures in `docs/screenshots/` come from that run.

**Prepared:** 2026-12-06
**Release channel:** Unsigned physical-device IPA for authorized sideload signing
**Status:** Build verified and delivered. Signed distribution, physical-device installation, and live-account testing were not performed in this environment.

---

## 1. What was delivered

A native SwiftUI iPhone and iPad app for FTC Team #36611, Wild Circuits, built from the strongest verified branch of the two supplied repositories. The app covers match-day competition, scouting, team search and watchlists, alliance selection, robot readiness, practice trials, team collaboration, film review, and one clearly labeled on-device assistant.

Two unsigned arm64 IPAs are included. They contain the same app source; the difference is the Xcode SDK used to compile the optional on-device film-review path.

| | Primary release | Compatibility build |
|---|---|---|
| File | `release/FTCTeamHub-1.5-10-xcode27-unsigned.ipa` | `release/FTCTeamHub-1.5-10-xcode26-unsigned.ipa` |
| Compiler | Xcode 27.1 (`DTXcode 2710`, `DTXcodeBuild 27A9275`) | Xcode 26.6 (`DTXcode 2660`, `DTXcodeBuild 17F113`) |
| iOS SDK | `iphoneos27.1` (`DTSDKBuild 24A94232`) | `iphoneos26.5` (`DTSDKBuild 23F81a`) |
| Film vision path | Compiled | Not compiled (`#if compiler(>=6.4)` false) |
| Size | 15,104,828 bytes | 15,427,540 bytes |
| SHA-256 | `c85ad3edc903404036c5d729f0e0ba09ab9aba915e6382345fa98aa39f7ee6f5` | `98d351fc892459e55734e1f2c2b7ee2288bb3910b6eb22cc3805d29cd31e2aa0` |
| Bundle ID | `com.wildcircuits36611.teamhub` | `com.wildcircuits36611.teamhub` |
| Version / build | 1.5 / 10 | 1.5 / 10 |
| Minimum iOS | 17.0 | 17.0 |
| Architectures | arm64 device | arm64 device |
| Signature | None (unsigned) | None (unsigned) |

The primary build is the recommended release candidate: it can run on iOS 17 and later and additionally contains the iOS 27 film-review implementation when installed on a supported iOS 27 device.

**Source commit:** `bc05ca7945c72a7d5e149bec4caf4617fb324b05`
**Branch:** `upgrade/teamhub-experience-ci` in `absingh-code/FTCTeamHub`
**CI run:** [47477616515](https://github.com/absingh-code/FTCTeamHub/actions/runs/47477616515), four of four jobs succeeded (`ipa`, `simulator`, `film-ipa`, `firebase`), 15m 24s.

The delivered app was frozen at that commit: at packaging time, no Swift, resource, asset, project, or Firestore-rule file had changed after the verified build. The original post-build changes were documentation, the release package, two verification scripts, a root README update, and one deploy-only Firestore composite index for chat. `release/app-source-manifest.txt` is a SHA-256 manifest of the 68 app-target files used for that build. The working tree now also contains post-release auth changes (70 files in `release/app-source-manifest.auth-work.txt`) that are **not** in either IPA. The manifest proves source integrity for the tree it describes; it does not by itself prove CI produced the binary. The source-to-binary link for the delivered build is the artifact `commit.txt` plus `git rev-parse HEAD` at `bc05ca7`, checked by `scripts/static-audit.py`.

> Why the source is frozen: a new IPA can only be produced by macOS/Xcode or the repository's macOS CI. This Windows environment has neither Xcode nor push access to trigger the workflow, and the artifact download requires an authenticated session. Changing app code would therefore produce source that no available toolchain could rebuild or verify. Delivering a verified build of the actual shipped source is the higher-integrity result.

---

## 2. Artifact provenance

| Item | Value |
|---|---|
| GitHub artifact, Xcode 26 IPA | `FTCTeamHub-unsigned-ipa`, 15,340,893-byte ZIP, GitHub digest `sha256:6c323fb731260d5b4776403edb31fea09ad7413e2ae868ce774bb834ddbadf1f` |
| GitHub artifact, Xcode 27 IPA | `FTCTeamHub-xcode27-unsigned-ipa`, 15,019,995-byte ZIP, GitHub digest `sha256:9b26b7ca7f7f66a71995365224ae8a249eb4cc78e5ca3b7227314ca99ea1a9a8` |
| IPA manifest, Xcode 26 | `98d351fc892459e55734e1f2c2b7ee2288bb3910b6eb22cc3805d29cd31e2aa0` |
| IPA manifest, Xcode 27 | `c85ad3edc903404036c5d729f0e0ba09ab9aba915e6382345fa98aa39f7ee6f5` |
| Commit recorded by both builds | `bc05ca7945c72a7d5e149bec4caf4617fb324b05` |

The downloaded artifact ZIP digests were recomputed locally and match the digests GitHub reports for the run. The IPAs inside match the `sha256.txt` manifests produced by the build script.

The artifact was retrieved through `nightly.link`, a public read-only bridge to GitHub Actions artifacts, because the GitHub artifact API requires authentication. No credentials were used. The artifact is public because the repository is public.

---

## 3. Verification evidence

### 3.1 Binary and bundle verification

`scripts/verify-ipa.py` was run against both IPAs. Full output: `release/verification/ipa-verification.txt`.

| Check | Result |
|---|---|
| ZIP integrity | Pass |
| Exactly one `Payload/*.app` bundle | Pass |
| Bundle identifier `com.wildcircuits36611.teamhub` | Pass |
| Marketing version 1.5 and build 10 | Pass |
| `MinimumOSVersion` 17.0 | Pass |
| iPhone and iPad device family | Pass |
| `UIRequiredDeviceCapabilities` includes `arm64` | Pass |
| Declared executable present | Pass |
| Mach-O 64-bit little-endian | Pass |
| Mach-O platform `iOS` (not Simulator) | Pass |
| Mach-O CPU `arm64` | Pass |
| Mach-O minimum OS 17.0 | Pass |
| `UILaunchScreen` configuration | Pass |
| Camera purpose string | Pass |
| Compiled asset catalog (`Assets.car`) | Pass |
| No `_CodeSignature`/`CodeResources` | Pass — genuinely unsigned |
| No `embedded.mobileprovision` | Pass |
| Embedded Firebase configuration matches bundle ID | Pass |
| Google callback URL scheme registered | Pass |
| Published SHA-256 matches | Pass |
| `sha256sum -c SHA256SUMS.txt` | Pass — both archives report `OK` (`release/verification/checksum-verification.txt`) |

### 3.2 Test evidence from the same commit

| Suite | Result | Evidence |
|---|---|---|
| `FTCTeamHubTests` | 14 tests, 0 failures | `release/ci/simulator-xcodebuild-test.log` |
| `NativeCollaborationTests` | 1 test, 0 failures (two native Firebase SDK clients, shared records, durable outbox replay) | same log |
| `WorkspaceSmokeTests` (UI) | 10 tests, 0 failures | same log |
| Firestore rules and collaboration | 9 tests, 0 failures, rerun locally on 2026-12-06 | `release/verification/firebase-emulator.log` |
| Release archive | `** ARCHIVE SUCCEEDED **` | `release/ci/xcode26-xcodebuild.log` |

The locally rerun Firebase suite used the repository's pinned `firebase-tools 13.35.1`, `firebase 11.10.0`, and `@firebase/rules-unit-testing 4.0.1` against the Firestore and Auth emulators, project `demo-ftcteamhub`. It covers two authenticated sessions, tenant isolation, invitation acceptance, chat delivery, task edits, offline replay, duplicate report protection, per-user votes, stock history, moderation, season handoff, and restoration conflicts.

### 3.3 Live provider check

On 2026-12-06 the public FTCScout API returned the schema the app decodes:

- `GET /rest/v1/teams/36611` returned Wild Circuits, rookie year 2026, Trenton, NJ.
- The `TeamEvents` GraphQL query returned three 2026 events, including `USNJSOM3` at Williamstown Middle School on 2026-11-15 with time zone `America/New_York`.
- `GET /rest/v1/events/2026/USNJSOM3/matches` returned played qualification matches with scheduled and actual ISO-8601 timestamps and alliance scores.

This confirms the live endpoint paths and field names, not a signed-in app session. FTCScout is a third-party provider; the app labels it as such.

### 3.4 Visual evidence

Seventeen 1.5 (10) captures from the CI simulator UI-test run on **iPhone 17 Pro, iOS 26.2**, using the labeled fixture workspace, were the visual evidence in this report; `docs/screenshots/` now holds 24 captures from the 2.0 app (run `51236013009`, commit `07595fb`). The 1.5 captures were real app captures from the same commit, not mockups. They included light and dark appearances, an accessibility text size, and the main competition, scouting, watchlist, brief, practice, issue, chat, and settings screens.

Those 1.5 captures showed a coherent dark/light native system, a consistent 20-point content column, tabular match numbers, a wide next-match surface, compact supporting tiles, and one blue accent. They also showed limits in those 1.5 captures:

- In the 1.5 captures, the floating iOS 26 tab bar covered a full row (for example Robot & CAD on Home) and the row beneath in some lists at rest. Team Hub 2.0 adds bottom clearance on Home, Hub and Robot Issue; the Robot Issue UI test and fresh capture verify History above the bar, while Home and Hub still need a device check.
- The 1.5 build kept an in-app launch overlay for about 1.85 seconds; 2.0 removes it.
- At Accessibility XXXL, the 1.5 sign-in chips hyphenated mid-word and pushed the Google card below the fold; 2.0 hides the chip row and fits all sign-in buttons.
- The fixture's Home capture shows “Match time unavailable” because it has no scheduled start. Time/zone rendering is code-verified, not capture-verified.

These 1.5 limits are recorded in `docs/known-limitations.md`; the 2.0 fixes are verified in CI run `50586177643` (and earlier run `50231836590`).

### 3.5 Server configuration

`firebase/firestore.indexes.json` originally configured a composite index for the chat query (`messages`: `createdAt` DESC, `__name__` DESC). This 1.5 review had no live Firebase project, and the emulator does not enforce composite indexes. On 2026-12-17 the index file was applied to a live project; the Firestore API rejected the `messages` composite index as unnecessary because chat orders only by `createdAt` and uses the automatic single-field index. The file now has no composite indexes and only disables indexing on `records.data`. Server configuration does not change the IPA.

---

## 4. Internal review

This is an internal engineering review, not a judge evaluation. Scores are deliberately conservative and tied to evidence.

| Area | Score | Evidence |
|---|---:|---|
| Visual fidelity | 7/10 | Native composition, consistent grid and type scale; the four December reference images were not available for a pixel comparison. |
| First impression | 8/10 | Real team mark, launch screen, coherent sign-in stack, provider-native Google button. |
| Spacing and typography | 7/10 | Consistent 20-point insets and tabular digits; only one device size is captured. The 1.5 tab-bar coverage is addressed in 2.0 source; Robot Issue is verified and Home/Hub still need a device check. |
| Content and branding | 8/10 | Correct team name and number, real FTCScout labels, no cloud-AI copy or generated artwork. |
| Account completion | 6/10 | Delivered 1.5 build: Google, email/password, verification, invites, optional phone; no live account test and no Apple/deletion. The 2.0 source adds Sign in with Apple, provider-aware reauthentication, deletion, sole-administrator handoff, invite cancellation, and local-cleanup retry; it compiles and passes simulator tests in CI but is unsigned and not live-tested. |
| Scouting depth | 8/10 | Match and pit capture, assignments, drafts, duplicate protection, CSV export, and unit coverage. |
| Match-day reliability | 7/10 | Offline packet, durable outbox, source stamps, brief; no physical venue test. |
| Accessibility | 6/10 | Large-text sign-in capture and accessibility labels in code; no VoiceOver or Switch Control audit. |
| Data and permissions | 8/10 | Nine emulator tests and the release rules at delivery; the post-release auth work adds three tests (12 total), administrator/departure rules, administrator invite listing, invite cancellation, and sole-admin departure coverage, exercised in the emulator but not against live accounts. No cross-tenant leak found. |
| Release readiness | 5/10 | Real unsigned IPA verified; no signed export, device install, or distribution review. |

No broken primary flow was found in the executed tests. The release blockers are distribution and external verification, not a failed build.

### Post-release account lifecycle work

The source tree now contains Sign in with Apple, provider-aware reauthentication, and in-app account deletion with a sole-administrator handoff, role-normalized departure, active-invite cancellation for unaided teams, and a local-cleanup retry journal. These changes are **not** in either delivered IPA and have not been through an Xcode build. They include new entitlements, a Firebase provider dependency, and Firestore rules changes. Treat the account-completion score as applying to the delivered build until a new signed archive and the live-account matrix in [`account-lifecycle.md`](account-lifecycle.md) exist.

---

## 5. Feature summary

- **Home:** team identity, sync state, wide next-match card with event-local time and alliance/station, quick actions, readiness counts, upcoming competitions, due tasks, critical issues, announcements, inventory alerts.
- **Events:** season selection, team event discovery, followed events, event search, schedule/rankings/teams/results sections, match detail, alliance breakdowns, official FIRST link, freshness stamps, offline event packet, full team calendar.
- **Scout:** match reports, pit reports, assignments, coverage gaps, draft autosave, review before submit, CSV export, legacy report access.
- **Teams:** exact/partial search with `FTC` and `#` normalization, event filter, personal watchlist with undo and durable sync, team profile and season history, comparison, alliance shortlist with role gates and revision checks.
- **Hub:** tasks, notebook, ideas with per-member votes, inventory and QR labels, stock history, robot issues, readiness checklists, battery log, engineering sprint, practice lab, match film, local assistant, scrimmages, chat, announcements with acknowledgement, message reports, roster and invitations, season handoff, workspace search, sync center, settings.
- **Accounts:** Firebase Google and email/password sign-in, verified email gate, password reset, optional phone linking, invitation acceptance, workspace switching, role-aware access, membership revocation handling, legacy store export. The working tree after `1.5 (10)` adds Sign in with Apple, provider reauthentication, in-app deletion with best-effort Apple token revocation, sole-administrator handoff, role-normalized departure, active-invite cancellation for unaided teams, and personal-data cleanup with a retry journal; none are in the delivered IPA. See [`account-lifecycle.md`](account-lifecycle.md).
- **On-device assistant:** Apple Foundation Models on iOS 26+ for text, iOS 27 for film frames, optional pinned Qwen2.5-0.5B MLX model with checksummed download, deterministic team-data lookups that work without a model.

---

## 6. Repository integration

Both supplied repositories were fetched with all branches and tags.

- `absingh-code/app` at `8cbc0a1` (archived in this portfolio as sanitized tip `277ea1d`, same tree; see `archive/README.md`) was inspected for Firebase/Google configuration, the legacy SwiftData models, the original sign-in and collaboration screens, and its destructive reset paths. Its `com.ftcteamhub.app` Firebase plist belongs to a different Firebase project and a different collection schema, so it was not merged into this build. The legacy models and a read-only legacy export path are preserved.
- `absingh-code/FTCTeamHub` at `c9c98b1` is the native rebuild. Its `upgrade/teamhub-experience-ci` tip `bc05ca7` is the strongest verified implementation: 12,051 Swift lines, 86 tracked files, four green CI jobs, and the only branch with the full scouting, competition, practice, film, assistant, scrimmage, portability, and rules-test stack.
- All other named branches were compared by log and tree. The bundle-identifier, collaboration-CI, emulator-retry, and shared-workspace fixes are already contained in the chosen tip.

Details and the legacy parity table are in `docs/source-inventory.md`.

---

## 7. How to verify this package

```bash
cd FTCTeamHub
(cd release && sha256sum -c SHA256SUMS.txt)
python3 scripts/verify-ipa.py release/*.ipa
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py
```

Expected: all four commands exit 0. The first proves the archives are real unsigned arm64 iOS device builds with the declared metadata. The second proves the app target still matches the source integrity manifest, that git HEAD is `bc05ca7`, and that no cloud-AI provider, private key, or unapproved signing file is present. `--self-test` proves the forbidden-file scan can actually see a `.p8`/`.env`; `--write-manifest` regenerates the manifest after an intentional change.

The IPA can also be inspected manually:

```bash
unzip -l release/FTCTeamHub-1.5-10-xcode27-unsigned.ipa | head
shasum -a 256 release/*.ipa
```

---

## 8. Installation and distribution

These are **unsigned** IPAs. They are not directly installable on a stock iPhone. Installing requires a signing identity and a provisioning profile that authorizes the device, applied by Xcode, Apple Configurator, or a sideloading tool. The signed bundle identifier must remain `com.wildcircuits36611.teamhub` for the embedded Firebase/Google configuration to keep working; changing it requires a matching Firebase iOS app and OAuth client.

A signed development/Ad Hoc export was not produced because this environment has no macOS keychain, signing certificate, provisioning profile, or access to the repository's signing Mac. Reproduce it with `scripts/build-signed-ipa.sh` on an authorized Mac; see `docs/release.md`.

---

## 9. Remaining blockers

1. **Signing:** no Apple signing identity, provisioning profile, or export options plist is available here.
2. **Physical device:** no authorized iPhone was connected; install, launch, camera, notifications, and performance are unverified on hardware.
3. **Live account:** no test Google or email account was used against the production Firebase project.
4. **Live event app session:** the provider API was checked directly, but the app was not exercised against a live event on a device.
5. **On-device assistant:** MLX and Apple Intelligence behavior, latency, memory, and thermal limits were not measured on a supported iPhone.
6. **Scrimmage/field test:** the section 19 usability test was not run with team members.
7. **Reference images:** the two original screenshots and the four December 5 references are not in the workspace, so exact visual comparison is impossible.

The full list, including deferred product areas, is in `docs/known-limitations.md`.
