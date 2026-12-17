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

## 2. Build and verify 2.0 on macOS and a device (highest delivery priority)

No Swift compiler, Xcode archive, simulator capture or physical-device run
exists for the 2.0 source on this Windows host.

- Run `xcodegen generate`, compile the app target, and fix any Swift or SwiftUI
  errors (especially the Operations screens, Create Team sheet, Roster promotion
  control, and coordinator offline gate).
- Run unit, native integration and UI smoke tests. Add a UI test for team
  creation, invite with workspace code, and coordinator-only finance visibility.
- Capture compact/large, light/dark and accessibility-size screenshots.
- Test two real Google accounts on a staging Firebase project: create a team,
  invite a scout/member/viewer, join with the workspace code, promote a member
  to admin, verify finance denial for non-coordinators, and test the 12-hour
  offline path separately for a member and a coordinator.
- Rules and the `records.data` index override are deployed to the live
  `wild-circuits-team-hub` project; verify the new finance collection and
  invite flow with real accounts on a device testing pass.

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

- Add `PrivacyInfo.xcprivacy` and complete App Store privacy/export review.
- Enable Firebase App Check for production.
- Add a production retention/anonymization policy for inactive roster names and
  old invitation emails.
- Add a server-side owner index to make local/remote account cleanup complete.

## 10. UI consistency, accessibility and performance

- Fix the launch overlay duration (remove the artificial 1.85-second wait).
- Fix tab-bar overlap and large-text sign-in/provider layout.
- Run VoiceOver, Switch Control, Reduce Motion, Reduce Transparency and largest
  text passes on device.
- Measure startup, search, save and scroll p50/p95 on a release device and page
  or window the `records`/`financeRecords` listeners as history grows.
- Extract user-facing strings into a localization catalog only if another
  language is required.
