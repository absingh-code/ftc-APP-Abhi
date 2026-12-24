# Remaining Work — Ranked Plan

This plan ranks the remaining work from the master prompt by risk and impact.
Items 1–2 protect the work already in the source tree. Items 3–8 add missing
domains. Items 9–10 cover release readiness.

## 1. Close the legacy finance boundary (highest security priority)

Finance records now live in the coordinator-only `financeRecords` collection,
and new rules block finance kinds in `records`. Pre-2.0 documents may still sit
in `records`, where Firestore cannot filter a collection `list` by kind.

- Write a backed-up coordinator migration that copies legacy `budget`,
  `financeEntry` and `purchase` documents to `financeRecords`, verifies totals
  and revisions, then deletes the originals.
- Re-run the migration dry run and conflict checks on staging.
- After migration, verify with a non-coordinator account that no finance
  document is listed or projected locally and that cached finance rows were
  purged.

## 2. Finish 2.0 device, live-account and signing verification (highest delivery priority)

CI run `50586177643` (commit `bac18cc`) compiled 2.0 on macOS and passed all four jobs: 20 unit tests, 2 native integration tests (including coordinator removal of a reported chat message), 10 UI smoke tests, 176 emulator tests, and two verified unsigned IPAs. The December 21 overhaul (commit `b8b7781`) adds 15 direct `createTeam`/`acceptInvite` tests (35 unit total), invite links preserved through sign-in, the `HubMark` logo and app icon, the stone/obsidian design system, the Appearance studio and rebuilt sign-in, Team Access, Home and Hub screens; CI run `50932046680` on commit `19e5d12` passes all four jobs with 38 unit-bundle tests (21 general + 2 native integration + 15 direct onboarding), 13 UI smoke tests, 176/176 emulator tests and both unsigned 2.0 (11) IPAs built. The live `wild-circuits-team-hub` backend has deployed rules (unchanged on Dec 21) and was smoke-tested through REST for email/password workspace creation and chat. On Dec 23, commit `07595fb` (CI run `51236013009`) adds the full-bleed obsidian splash with a code-drawn text-free frosted orb, the slim `HubMark` and new icon, the Alabaster/Obsidian & Titanium palettes with monochrome Obsidian as the default accent, and smoother transitions; all four jobs pass with 38 unit-bundle tests, 14 UI smoke tests and 176/176 emulator tests, both unsigned 2.0 (11) IPAs were downloaded and verified with `verify-ipa.py`, and the 24 captures in `docs/screenshots/` come from that run. Commits `ffa8d20` and `69a2e42` add the manual App Store signed-release workflow (`.github/workflows/app-store.yml`), the three-device App Store screenshot workflow (`.github/workflows/app-store-screenshots.yml`) and the fixture scheduled time; see [`app-store/submission-runbook.md`](app-store/submission-runbook.md). Screenshot run `51435711687` on `c3f9b09` passed on attempt 5 and produced the 30 reviewed PNGs in `docs/app-store/screenshots/` (iPhone 17 Pro Max, iPhone 17 Pro, iPad Pro 13-inch (M5); 10 screens per device, iOS 26.5, Xcode 26.6). The signed workflow ran three times on 2026-12-24: run `51493182234` (run 1, commit `637609b`) lost attempt 1 to the macOS runner queue and failed attempt 2 in `xcodebuild archive` because automatic signing asked for a development profile (fixed in `f279b68`, which archives unsigned, ad-hoc signs the device entitlements and cloud-signs at export); run `51498210424` (run 2, build 12) archived and exported a valid signed IPA but stopped at the `codesign -dv` authority check on macOS 26.6 (fixed in `7323020` with `codesign -dvv`); and run `51501641803` (run 3, build 13, commit `7323020`) passed every step and uploaded the signed 2.0 (13) IPA to App Store Connect (artifact `FTCTeamHub-app-store-3`).

- Add UI tests for team creation, invite with workspace code, and coordinator-only finance visibility (the 14 UI smoke tests cover the launch splash, sign-in/verification, home, work, scouting, chat, practice, robot issues, readiness, sprint, Hub and the invite sheet with fixture data, Team Access Join/Create (`testTeamAccessJoinAndCreate`) and the Appearance studio (`testAppearanceStudio`), but real team creation, real invites and finance still run only in unit and emulator tests).
- Test interactive Google and email sign-in, verification-email delivery, password reset, create team, invite a scout/member/viewer, join with the workspace code, promote a member to admin, verify finance denial for non-coordinators, and test the 12-hour offline path separately for a member and a coordinator.
- Do a visual pass of the December 23 Obsidian & Titanium pass on simulator/device for the screens not yet captured (the splash transition in motion, dark Appearance studio, System surface mode, Signal and Emerald accents, Operations, account deletion, live sign-in) and review the 24 refreshed captures (run `51236013009`, commit `07595fb`) on a device. Review the committed App Store sets in `docs/app-store/screenshots/` once more before upload; capture the remaining internal screens plus compact iPhone, landscape and Operations screenshots; verify the iOS 26 tab bar clearance on device.
- Paid Apple Developer membership is active; the App ID with Sign in with Apple, Services ID, Sign in with Apple key, App Store Connect Admin Team API key and four GitHub Actions secrets are set (verified 2026-12-24). The signed workflow now works: run `51501641803` (run 3, build 13, commit `7323020`) archived unsigned, cloud-signed at export, verified with `codesign -dvv` and `verify-ipa.py --signed`, and uploaded build 2.0 (13) to App Store Connect on 2026-12-24 (artifact `FTCTeamHub-app-store-3`; SHA-256 `6ee88559fca23c6f22a91daee6d225f0b842c22e410e9f698107b26921599349`). Run 1 (`51493182234`, commit `637609b`) failed in the archive because automatic signing asked for a development profile (fixed in `f279b68`), and run 2 (`51498210424`, build 12) archived and exported a valid signed IPA but stopped at the `codesign -dv` authority check on macOS 26.6 (fixed in `7323020`). Next: check TestFlight processing for build 2.0 (13), confirm the App Store Connect record (`FTC Workspace`, iOS only), configure the Firebase Apple provider (Services ID + Sign in with Apple key), then run the device tests on build 2.0 (13).
- Test Sign in with Apple, provider reauthentication and in-app account deletion on a physical device with the TestFlight build.

## 3. Finance depth

- Reimbursements with claimant, receipt, approval and paid state.
- Sponsors, donations and fundraising pledges; distinguish pledged from
  received income.
- Multi-currency with an explicit workspace currency and conversion record.
- Receipt storage and deterministic PDF reports; keep finance attachments
  coordinator-only.
- A delegated finance capability (rules + custom claims or scoped role) if
  mentors need to delegate without granting full coordination.

## 4. Procurement, BOM and inventory reservations

- Vendor records, purchase orders, partial deliveries and receipts.
- Explicit reservation transactions against inventory with attributed history.
- BOM versions per robot revision, bulk import/export, and a diff view between
  revisions.
- Make request-to-expense idempotent with a server transaction or recoverable
  orchestration.

## 5. Full robot-revision workspace

- Immutable robot revisions with configuration snapshots.
- Subsystem and component/port maps, CAD version records linking to the
  existing Robot & CAD surface.
- Design decision log tied to revisions and practice trials.
- Maintenance and repair history linked to issues and inventory.

## 6. Rulebook knowledge base and assistant quality

- Versioned official manual ingestion with season indexes and exact rule lookup.
- Citation validation so answers show the rule number, section and source
  version; refuse unsupported claims.
- Build an 80–120 question human-reviewed evaluation set (accuracy, citation
  validity, latency, memory) on supported devices; keep all inference
  on-device.

## 7. Outreach, documents and reports

- Outreach events, partner/sponsor records, volunteer roles and follow-up tasks.
- Document library with versioned uploads and ownership.
- Deterministic season, coverage, finance and procurement reports in PDF/CSV.
- Expand workspace search across rules, film markers, documents and revisions
  with a single index.

## 8. Notifications and administration

- APNs registration, per-category preferences, quiet hours, deduplication and
  cancellation when meetings or events move.
- Roster and admin tools: mentor provisioning UI, promotion/demotion audit
  history, configurable role matrix screen, and server-side safeguards for
  sole-administrator continuity.
- Move account deletion/handoff and invite cleanup to a trusted backend
  transaction so races cannot leave a team without an administrator.

## 9. Privacy, security and compliance

- `PrivacyInfo.xcprivacy`, export-compliance key, unsigned CI IPA checks, the three App Store screenshot sets, signed-IPA verification and the signed upload of 2.0 (13) are done; complete the App Store Connect App Privacy and export answers, the TestFlight device test and the Xcode privacy report.
- Enable Firebase App Check for production.
- Add a production retention/anonymization policy for inactive roster names and
  old invitation emails.
- Add a server-side owner index to make local/remote account cleanup complete.

## 10. UI consistency, accessibility and performance

- Launch is now the obsidian splash with a code-drawn frosted orb, captured at rest by `testLaunchSplash`; the splash transition in motion still needs a device check. Accessibility XXXL sign-in layout is fixed, and iOS 26 bottom tab-bar clearance is added to Home, Hub and Robot Issue (Robot Issue verified; Home and Hub still need a device check).
- Run VoiceOver, Switch Control, Reduce Motion, Reduce Transparency and largest
  text passes on device.
- Measure startup, search, save and scroll p50/p95 on a release device and page
  or window the `records`/`financeRecords` listeners as history grows.
- Extract user-facing strings into a localization catalog only if another
  language is required.
