# Operations — Finance, Procurement, Part Plan and Meetings

Operations is the team's back office. It sits one level below Hub and is built
from the same shared records, offline outbox and Firestore rules as the rest of
the workspace. It is deliberately not a bank, a payment processor or an
automatic ordering system.

## Where it appears

- **Home** — a compact “Operations · Season …” panel. Coordinators see the
  remaining plan and pending approvals; other roles see part shortages, the next
  meeting and a restricted-finance notice. Tapping it opens Operations.
- **Hub → Operations** — coordinators see the full overview plus Finance &
  Budget and Procurement links; other roles see Part Plan and Meetings plus a
  restricted-finance notice.
- **Workspace search** — finance entries and purchase requests appear only for
  coordinators; part plan lines and meetings appear for every active member.
- **Settings → Team Handoff** — the coordinator-only JSON export reads both
  `records` and `financeRecords`; the restore tool routes finance kinds back to
  `financeRecords`.

## Data model

Money is stored as integer cents (`Int`). No binary floating point is used for
amounts.

| Entity | Fields |
|---|---|
| `BudgetCategory` | id, name, plannedCents, season, created, updated |
| `FinanceEntry` | id, kind (`expense`/`income`), amountCents, paidCents, date, categoryID?, vendor, purpose, status, requestedBy, approvedBy?, season, created, updated |
| `PurchaseRequest` | id, title, vendor, estimatedCents, status, categoryID?, requestedBy, approvedBy?, expenseID?, season, notes, created, updated |
| `PartPlanLine` | id, robotRevision, partName, partNumber, requiredCount, onHandCount, unitCents, supplier, notes, created, updated |
| `TeamMeeting` | id, title, date, facilitator, agenda, notes, decisions, attendance, created, updated |

Statuses:

- Expense: `submitted`, `approved`, `paid`, `canceled`.
- Income: `submitted`, `received`, `canceled`.
- Purchase: `draft`, `submitted`, `approved`, `ordered`, `received`, `canceled`.

Every record uses the shared envelope `{kind, key, author, actor, revision,
prior, deleted, data, updatedAt}`. Finance kinds (`budget`, `financeEntry`,
`purchase`) are stored under `workspaces/{team}/financeRecords/{kind}:{uuid}`.
Part plan (`bomLine`) and meeting (`meeting`) records stay in
`workspaces/{team}/records/{kind}:{uuid}`. No new Firestore index is required;
the `records` listener loads regular team records and, only for coordinators,
a second listener loads `financeRecords`.

## Money model

The plan and the ledger are separate facts:

- `plannedCents` — the team's approved allocation, entered by a coordinator.
- `submitted` — a request that has no budget effect.
- `approved` — the unpaid balance (`amountCents - paidCents`) is a commitment.
- `paid` — `paidCents` is recorded spend and the unpaid balance remains a
  commitment. This supports partial payment without counting the same money
  twice.
- `canceled` — excluded from every total but kept in the ledger.
- `received` income — recorded separately from the plan; it does not silently
  increase a category.

`OperationsMath.summary` computes:

```
planned    = Σ category.plannedCents
spent      = Σ min(paidCents, amountCents) for approved/paid expenses
committed  = Σ (amountCents - min(paidCents, amountCents)) for approved/paid expenses
remaining  = planned - spent - committed
```

Worked example from the brief: a $500 category, a $100 approved request and $60
recorded against it produce **$60 spent, $40 committed and $400 remaining**.
Canceling the remaining commitment leaves **$440 remaining**. The unit test
`testFinanceSummaryTracksPartialPaymentAndCancellation` encodes this case.

Property tests in `Tests/FTCTeamHubTests.swift`:

- partial payment, cancellation and submitted requests;
- received versus promised income;
- parsing `$1,234.56`, rejecting `1.234`, negatives and non-numeric input;
- shortage arithmetic and a `SharedRecord` round trip preserving cents and season.

## Permissions

Rules are authoritative; the UI hides restricted actions and content as a
convenience.

| Action | Admin / mentor (coordinator) | Member / scout | Viewer |
|---|---|---|---|
| Read budget, ledger, purchase requests | Yes | No | No |
| Read part plan and meeting minutes | Yes | Yes | Yes |
| Export finance/procurement CSV | Yes | No | No |
| Create/edit/delete finance entries, budgets, purchase requests | Yes | No | No |
| Create/edit a part plan line | Yes | Yes | No |
| Create/edit/delete meeting minutes and attendance | Yes | No | No |
| Create a follow-up task | Yes | Yes | No |

`financeKind(kind)` limits the finance collection to `budget`, `financeEntry`
and `purchase`. Firestore rules require `coordinator(team)` (an active `admin`
or `mentor`) for all reads and writes on `financeRecords`, and reject finance
kinds in `records` on create and update. Finance updates require the exact prior
revision, a new revision and an unchanged kind. `validApprover` requires
`approvedBy` to be the acting coordinator, another active coordinator, or the
approver already preserved on the record. The UI also restricts every finance
entry point to coordinators; non-coordinators see a locked notice.

`SharedWorkspace` starts the `financeRecords` listener only for coordinators.
For a non-coordinator opening a workspace on a device that previously held a
coordinator session, the initializer removes cached finance rows from
SwiftData, drops finance entries from the local confirmed snapshot and removes
queued finance writes before the UI is shown.

## Offline and sync

New records go through `SharedRecord.capture`, so the existing durable outbox,
revision check, retry and conflict controls apply. `PendingWorkspaceWrite`
chooses `financeRecords` or `records` from the record kind. The outbox is
considered online only after every required listener has delivered a fresh
server snapshot (`records` for everyone, both `records` and `financeRecords` for
coordinators); a cache-only snapshot from one collection clears the online
state when any required collection is offline. `recordsReady` follows the same
required set (or a non-empty local non-finance snapshot for limited offline
reopening). Coordinator workspaces are **not** reopened from the 12-hour offline
membership cache: opening one requires a fresh online role check, so a removed
or demoted coordinator cannot reopen cached finance data offline. Members,
scouts and viewers can still reopen their cached non-finance records offline,
and the client refuses to project legacy finance kinds from `records` for those
roles. The local finance purge is fail-closed in the workspace initializer: if
purging SwiftData, scrubbing the confirmed snapshot or removing queued finance
writes fails, the workspace does not open and the error is surfaced. A pending
write is visible as “waiting to sync” in Sync; a finance edit is not silently
merged into a teammate's revision.

## What the screens do

- **Finance** — remaining plan and progress, planned/paid/committed/income
  metrics, pending approvals, category bars, ledger rows with status, add/edit
  entry sheet, category editor, CSV export through the system share sheet.
  Coordinator-only.
- **Procurement** — open estimated value, grouped status lanes, request editor,
  approval attribution, a “Record received expense” action guarded by
  `expenseID` and a request-derived ledger id, coordinator-only CSV export.
  Coordinator-only.
- **Part plan** — required versus on hand by robot revision, shortage units and
  estimated cost, editor for writers, “Create purchase request” from a shortage
  for coordinators.
- **Meetings** — next-meeting panel, upcoming/past list, agenda, minutes,
  decisions, voluntary attendance toggles, follow-up task for writers,
  coordinator-only edit/delete.

## Verification status

- Firestore/Auth emulator: **176 tests pass** — 14 collaboration tests in
  `firebase/workspace.test.mjs` plus 162 edge-case tests in
  `firebase/edge-cases.test.mjs`. Coverage includes coordinator-only finance
  reads/writes, role and outsider denial, cross-team isolation, 17-member teams,
  workspace creation and duplicate-code rejection, email-bound invite acceptance,
  promotion/revocation, finance validation bounds, approver preservation, part
  plan and meeting rules, restore routing, real Auth emulator Google sessions,
  real email/password create-team, invite, join, unverified denial, active role
  preservation, finance denial and revoke/re-invite/rejoin flows, plus a separate
  verified-email claims test for mixed-case invites. Run with:

  ```bash
  PATH="../.tools/node/node-v22.14.0-win-x64:$PATH" \
  node firebase/node_modules/firebase-tools/lib/bin/firebase.js emulators:exec \
    --only firestore,auth --project demo-ftcteamhub \
    "node --test firebase/workspace.test.mjs firebase/edge-cases.test.mjs"
  ```

- Swift sanity: `python3 scripts/swift-sanity.py` checks delimiters, duplicate
  types, model registration, record-kind wiring and the presence of view
  declarations. It does not parse Swift types, type-check expressions or prove
  that a SwiftUI body compiles.
- **Not verified:** no Xcode/SwiftUI build, Swift compiler run, simulator
  capture, VoiceOver pass or live-device run exists for these screens. They are
  source-written, not a compiled or shipped binary. The delivered IPAs remain
  1.5 (10) and do not include this module.

## Limits

- USD only. Multi-currency is not implemented; a new currency must be designed
  together with totals, receipts and reporting.
- No vendor records, purchase orders, receipts or payment collection. The app
  records planning and manual status changes.
- **Legacy finance data in `records`:** versions before 2.0 wrote budget, ledger
  and purchase records into `records`. The new rules deny creating or updating
  finance kinds there and deny direct `get` by non-coordinators, but Firestore
  cannot filter a `records` collection `list` by document kind. Any legacy
  finance documents still in `records` must be moved to `financeRecords` (or
  deleted) by a coordinator migration before treating finance data as private.
  The client skips finance kinds in `records` snapshots for non-coordinators so
  legacy records are not applied to their local SwiftData store. All new writes
  and restored exports route to `financeRecords`; Team Handoff emits each
  document ID once and prefers the `financeRecords` copy.
- The purchase-to-expense action is two outbox writes, not a Firestore
  transaction. The ledger UUID is derived from the request UUID so a retry
  targets the same document instead of creating a second expense, but that is
  not a guaranteed idempotent operation: a partial failure can briefly leave the
  request marked received without a synced ledger row, or vice versa.
  Retry/conflict handling is the existing Sync flow.
- No BOM reservation against inventory; the part plan is a typed plan, not a
  live stock ledger.
- Finance approval is coordinator-only, not a separate finance role.
- No PDF report or scheduled reminders.
- Attendance is a voluntary check-in, not a location or monitoring feature.
