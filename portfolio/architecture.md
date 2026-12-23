# Architecture Summary — Team Hub 2.0

This is a portfolio-level overview. The detailed contracts live in [`../docs/architecture.md`](../docs/architecture.md), [`../docs/schema.md`](../docs/schema.md), [`../docs/operations.md`](../docs/operations.md) and [`../docs/account-lifecycle.md`](../docs/account-lifecycle.md).

## Product shape

One native iOS 17+ SwiftUI app for any FIRST Tech Challenge team. The app supports multiple private workspaces per signed-in account. Each workspace has members, roles, shared records, a private chat, competition/scouting data, engineering workflow, and operations for administrators/mentors.

```text
┌──────────────────────────── iPhone / iPad ────────────────────────────┐
│ SwiftUI views (Today, Competition, Scout, Teams, Hub, Team, Settings) │
│              │                                                        │
│ Design system (DS, Console) + accessibility/localization primitives   │
│              │                                                        │
│ View models / AuthenticationViewModel                                 │
│              │                                                        │
│ SwiftData local projection  ⇄  SharedWorkspace                        │
│   • confirmed records snapshot       • required listeners             │
│   • pending outbox queue             • role/cache purge               │
│   • workspace-scoped files           • legacy finance skip            │
│              │                                                        │
│ Local services: FTCScout client, LegacyArchive, TeamPortability,      │
│ Local Assistant (Apple Foundation Models / optional MLX), Film library│
└──────────────┼────────────────────────────────────────────────────────┘
               │ Firebase Auth + Cloud Firestore (TLS)
┌──────────────▼────────────────────────────────────────────────────────┐
│ Firebase project (wildcircuits36611)                                   │
│  • Authentication: Google, password/email, Apple, optional phone       │
│  • Firestore: workspaces/{team}, members, invites, records,            │
│    financeRecords (coordinator-only), messages, scouting, etc.         │
│  • Security rules = server-side authorization boundary                 │
└────────────────────────────────────────────────────────────────────────┘
```

## Authentication and membership

- Verified accounts only: `google.com`, `password` with verified email, `apple.com` with verified email; optional phone linking does not replace the verified email requirement.
- Any verified account can create a workspace. `createTeam` writes the workspace (`createdBy`), creator's `admin` member document and `workspaceUsers/{uid}/memberships/{team}` index in one atomic batch. Rules reject claiming an existing ID or creating a workspace without the matching admin member and index.
- Joining requires an admin/mentor-created invitation bound to the teammate's exact verified email plus the workspace code. Invite roles are `member`, `scout`, `viewer`.
- Administrators can promote an active `mentor`, `member`, `scout` or `viewer` to `admin`. Mentors are provisioned by trusted administration.
- Members can leave only by setting their own member document to `active: false` and `role: member`, preventing inactive privilege labels.
- Membership lookup is cached for 12 hours only after a successful server lookup. Sign-out or a detected role change invalidates it.
- Coordinator workspaces are **never reopened from the offline membership cache**. Opening one requires a fresh online role check so removed/demoted coordinators cannot read cached finance data offline. Non-coordinators may reopen cached non-finance workspace data offline.

## Roles and finance boundary

| Capability | Admin | Mentor (coordinator) | Member | Scout | Viewer |
|---|---|---|---|---|---|
| Read/write shared team records | Yes | Yes | Yes (subject to record rules) | Scoped | Read-only rules |
| Read/write `financeRecords` | Yes | Yes | Denied | Denied | Denied |
| Open finance/procurement/part plan/meetings | Yes | Yes | Restricted notice / no finance | Restricted | Restricted |
| Invite teammates (`member`, `scout`, `viewer`) | Yes | Yes | No | No | No |
| Promote to admin / handoff ownership | Yes | No | No | No | No |
| Read/write legacy finance doc directly | Yes | Yes | Denied | Denied | Denied |

Finance kinds are `budget`, `financeEntry` and `purchase`. They live in `/workspaces/{team}/financeRecords/{id}` and are rejected from `records`. Rules enforce coordinator-only reads/writes and field validation (integer-cent amounts, allowed categories/statuses, approver preservation). `docs/operations.md` and `docs/migration.md` §6b describe legacy records in `records`: Firestore cannot filter a `list` by kind, so pre-2.0 finance documents must be migrated out; the client refuses to project finance kinds for non-coordinators and purges all local finance state fail-closed.

## Shared records and offline model

- Firestore is authoritative. Records use an envelope with `kind`, `key`, `data`, `revision`, `deleted`, author, timestamps and approver fields for finance where applicable.
- The client keeps a SwiftData projection scoped by Firebase project, account and team, plus a pending outbox with revision checks. Remote writes fail on stale revisions; queued edits replay when online.
- Online state requires fresh server snapshots from **every** required collection (`records` for all roles, plus `financeRecords` for coordinators). A cache-only snapshot from any required collection clears online; pending-write snapshots do not confirm state.
- Team Handoff exports both `records` and `financeRecords` for coordinators, deduplicates IDs preferring `financeRecords`, and restore routes finance kinds back to `financeRecords`.
- Local snapshots use file protection; non-coordinator workspace opening fails closed if finance purge, snapshot scrub or queue scrub fails.

## Records and Operations

Record kinds cover tasks, engineering notes, issues/repairs, inventory, practice trials, scrimmages, meetings, part plan, budget, finance entries, purchases and more (22 kinds in `SharedRecord.swift`). Operations uses USD integer-cent arithmetic to avoid floating-point errors, supports approved commitments with partial payment, request-linked received expenses, shortage cost from BOM vs stock, and meeting follow-up tasks. See `docs/operations.md` for the money math and validation matrix.

## Local Assistant and film

- Only AI surface. No cloud provider, no API key, no prompt/frame upload by the app.
- Team/event/schedule facts use deterministic lookups.
- General FTC questions and iOS 27 film review use Apple Foundation Models when eligible and available.
- Optional MLX path (`Qwen2.5-0.5B-Instruct-4bit`, pinned revision, ~290 MB) downloads from Hugging Face with HTTPS, size/SHA-256 verification, 700 MB free-space check and 5 GB RAM requirement; disabled in simulator. Film imports stay in the app's local library on device.
- No 80–120 question human-reviewed evaluation or latency/memory benchmarks have been run yet; answers are unverified explanations. See `docs/assistant.md`.

## Verification architecture

- Firestore/Auth emulator tests: `firebase/workspace.test.mjs` (14) + `firebase/edge-cases.test.mjs` (162) = **176**. Tests cover rules and Auth flows, including real Auth emulator Google and email/password sessions, team creation atomicity, invites, unverified denial, active-member role preservation, revoke/re-invite/rejoin, multi-team and 17-member setups, finance denial/validation, approver preservation, part plan/meeting roles and restore routing.
- Static audit: `scripts/static-audit.py` verifies the app source manifest, privacy manifest, export key, icon opacity, rules markers, required docs, secret/private-key exclusions and commit ancestry. Self-test proves forbidden-file detection.
- Swift structural sanity: `scripts/swift-sanity.py` checks delimiters, duplicate types, SwiftData schema wiring, record kinds and view counts without compiling SwiftUI.
- Native tests run on GitHub Actions macOS CI: run `50932046680` (commit `19e5d12`) passes 38 tests in the unit bundle (21 general, 2 collaboration integration and 15 direct `createTeam`/`acceptInvite` tests) plus 13 UI smoke tests, and builds two unsigned 2.0 (11) IPAs. The UI tests also cover Hub and the invite sheet (fixture administrator), Team Access Join/Create (`testTeamAccessJoinAndCreate`) and the Appearance studio (`testAppearanceStudio`, which scrolls so the Clock control with its selected 24-hour pill sits above the floating tab bar while the Cobalt swatch stays visible). `CompetitionWorkspace.refreshAll()` is the single refresh path (stale refresh and Events pull-to-refresh route through it), and `testRefreshAllBypassesCacheAndPublishesFreshEvents` exercises the cache bypass and fresh publish with a stubbed FTCScout client. Physical-device, iPad, VoiceOver and signed interactive Apple/Google sign-in verification remain open. The December 23 pass (commit `07595fb`, CI run `51236013009`) adds `testLaunchSplash` (14 UI smoke tests), the obsidian code-drawn orb splash and the monochrome Obsidian default, and passes all four jobs.

## Known architecture gaps

- Operations flows and the coordinator finance gate still need signed-in verification on a device. The live backend (`wild-circuits-team-hub`) has the iOS app, Email/Password and Google providers, rules and the `records.data` index override deployed; email/password workspace creation and chat ordering were verified through the API on 2026-12-17 (chat needs no composite index). The Firebase Apple provider and Sign in with Apple capability are not enabled yet.
- App Check is not configured.
- Offline role cache duration is 12 hours for non-coordinator access; revocation catch-up during airplane mode is limited to that window.
- Legacy finance `records` list exposure remains a Firestore limitation until migration runs.
- No notifications/APNs capability, full robot revision history, document library, outreach CRM, rulebook retrieval/citation system, shared film upload or multi-currency.
- Account deletion is client-orchestrated; an owner index and trusted backend transaction are required for a hard guarantee.
- iPad, landscape, compact iPhone, VoiceOver and large-text layouts are incompletely tested.
