# Data Schema

Two stores share one logical model:

- **SwiftData** is the on-device projection and the source of local drafts.
- **Firestore** is authoritative for shared team records, chat, announcements, votes, roster, season, and the Operations records. Finance kinds (`budget`, `financeEntry`, `purchase`) live in the coordinator-only `financeRecords` collection; part plan (`bomLine`) and meeting (`meeting`) records live in `records`.

Every shared entity is encoded as a `SharedRecord` envelope. The doc ID is always `kind:key`.

## 1. Firestore paths

```
workspaces/{teamId}
  name, number

workspaces/{teamId}/members/{uid}
  name, role, active, joinedAt

workspaces/{teamId}/invites/{emailLowercased}
  role, active, invitedBy, invitedAt
  acceptedBy                     (after acceptance)

workspaceUsers/{uid}/memberships/{teamId}
  joinedAt

workspaceUsers/{uid}/watchlists/{teamId}/teams/{teamNumber}
  name, region?, active, operation, updatedAt

workspaces/{teamId}/records/{kind:key}
  kind, key, author, actor, revision, prior, deleted, data, updatedAt
  records/{kind:key}/stockChanges/{revision}
    actor, before, after, createdAt

workspaces/{teamId}/financeRecords/{kind:key}
  kind, key, author, actor, revision, prior, deleted, data, updatedAt
  (coordinator-only: budget, financeEntry, purchase)

workspaces/{teamId}/messages/{uuid}
  sender, text, createdAt, link?
  (team-lead/coordinator delete allowed for moderation)

workspaces/{teamId}/announcements/{uuid}
  sender, text, createdAt, link?, eventID?, requiresAcknowledgement?
  announcements/{uuid}/acknowledgements/{uid}
    createdAt

workspaces/{teamId}/votes/{ideaID:uid}
  ideaID, uid, active, updatedAt

workspaces/{teamId}/messageReports/{messageID:uid}
  messageID, reporter, reason, status, createdAt
  reviewedBy, reviewedAt, reviewNote   (after review or message removal)

workspaces/{teamId}/settings/season
  active, previous, actor, updatedAt

workspaces/{teamId}/seasonHistory/{year}
  active, previous, actor, updatedAt
```

`teamId` is a lowercase workspace identifier: letters, digits, hyphens, 4–64 characters. The display team number is stored in `workspaces/{teamId}.number`.

A verified account can create a new workspace from the app. One atomic batch writes `workspaces/{teamId}` (`name`, `number`, `createdBy`, `createdAt`), the creator's `members/{uid}` document with role `admin`, and `workspaceUsers/{uid}/memberships/{teamId}`. The rule rejects claiming an existing workspace ID. Other users join with an administrator-issued invitation for their verified email plus the workspace code; roles accepted by the invitation flow are `member`, `scout` and `viewer`. A mentor role is provisioned by trusted administration (an administrator console/script); an active administrator can promote a `mentor`, `member`, `scout` or `viewer` to `admin`. The invite flow and ordinary membership updates do not accept arbitrary role changes.

## 2. Record kinds

`SharedRecordKind` has 22 cases:

```
task, note, idea, inventory, teamEvent, matchReport, pitReport,
scoutAssignment, issue, checklistTemplate, checklistRun, matchPlan,
practiceSession, practiceTrial, shortlist, scrimmage, scrimmageRound,
budget, financeEntry, purchase, bomLine, meeting
```

Keys:

| Kind | Key | Example |
|---|---|---|
| `task`, `idea`, `inventory`, `issue`, `pitReport`, `checklistRun`, `practiceSession`, `practiceTrial`, `scrimmage`, `scrimmageRound`, `budget`, `financeEntry`, `purchase`, `bomLine`, `meeting` | UUID | `financeEntry:5E3A…` |
| `note` | UUID | `note:…` |
| `teamEvent` | UUID | `teamEvent:…` |
| `checklistTemplate` | stable template key | `checklistTemplate:pre-match` |
| `matchReport`, `scoutAssignment` | `matchKey:team:author` | `2026:USNJSOM3:1:36611:<uid>` |
| `matchPlan` | match key | `2026:USNJSOM3:1` |
| `shortlist` | event ID | `2026:USNJSOM3` |

A record payload must be under 60,000 bytes, have a non-empty key, and contain no `/`. Envelopes allow at most 30 top-level data keys.

## 3. Identity rules

- Team: provider team number.
- Season: provider season start year.
- Event: `season:CODE`, code uppercased.
- Match: `season:EVENT_CODE:providerMatchID`.
- Report: `matchKey:teamNumber:authorUID`.
- Shortlist: event ID.

If any component is missing, the app does not invent one. A record key that cannot be formed is not written.

## 4. SwiftData entities

| Entity | Key fields |
|---|---|
| `AppUser` | id (unique), name, email, role, profileImageURL, isActive, lastSeen |
| `TaskItem` | id, title, assignedToID, status, priority, deadline, tags, dateCreated, notes |
| `NotebookEntry` | id, authorID, authorName, content, tags, hardwareConfigLinked, timestamp |
| `Idea` | id, title, body, authorID, upvotes, comments, dateCreated |
| `InventoryItem` | id, name, quantity, lowStockThreshold, location, status, lastChecked |
| `TeamEventRecord` | id, name, date, location, notes, readinessChecklist |
| `ScoutingRecord` | legacy id, matchNumber, teamScouted, authorID, scores, notes, eventCode, timestamp |
| `MatchObservation` | identity (unique), matchKey, eventCode, season, providerID, matchLabel, team, author, schemaVersion, submittedAt, game fields, notes, timestamps |
| `PitObservation` | id, team, season, eventCode, author, drivetrain, mechanisms, autonomous, startPositions, capabilities, dimensions, reliability, notes, created |
| `ScoutAssignment` | identity (unique), match/team/scout fields, author, timestamps |
| `RobotIssue` | id, title, detail, subsystem, severity, status, owner, resolution, practiceTrialID, timestamps |
| `ChecklistTemplate` | key (unique), title, items |
| `ChecklistRun` | id, templateKey, items, completedIndices, completedBy, completed, created |
| `MatchPlan` | matchKey (unique), strategy, field, queueTime, logisticsEditor/Updated, updated |
| `PracticeSession` | id, season, title, robotRevision, conditions, targetPercent, created, readyBy, readyAt |
| `PracticeTrial` | id, sessionID, outcome, duration, note, author, created |
| `AllianceShortlist` | eventID (unique), teams, previous, updated, editor |
| `Scrimmage` | id, season, name, venue, starts |
| `ScrimmageRound` | id, scrimmageID, number, scheduled, red, blue, scoutID, driveLeadID, status, scores |
| `BudgetCategory` | id, name, plannedCents, season, created, updated |
| `FinanceEntry` | id, kind, amountCents, paidCents, date, categoryID?, vendor, purpose, status, requestedBy, approvedBy?, season, timestamps |
| `PurchaseRequest` | id, title, vendor, estimatedCents, status, categoryID?, requestedBy, approvedBy?, expenseID?, season, notes, timestamps |
| `PartPlanLine` | id, robotRevision, partName, partNumber, requiredCount, onHandCount, unitCents, supplier, notes, timestamps |
| `TeamMeeting` | id, title, date, facilitator, agenda, notes, decisions, attendance, timestamps |

`ScoutingRecord` is retained for reading old stores. New match reports use `MatchObservation`.

SwiftData stores the update time in a property named `updatedAt` on `MatchObservation`, `RobotIssue`, `MatchPlan`, `AllianceShortlist`, `BudgetCategory`, `FinanceEntry`, `PurchaseRequest`, `PartPlanLine` and `TeamMeeting`, with `@Attribute(originalName: "updated")` for lightweight migration and a computed `updated` accessor. SwiftData returned 2001-01-01 for a stored field named `updated`; shared-record payload JSON keys stay `updated`, and `@Query` sorts use `\.updatedAt`.

## 5. Match observation schema

For the 2026 game, `schemaVersion = 1`; other seasons use `0`.

Fields include:

- Identity: `identity`, `matchKey`, `eventCode`, `season`, `providerID`, `matchLabel`, `team`, `author`.
- Autonomous: `autoLeave`, `autoPark`, `autoHiveTips`, `autoNotes`.
- Teleop: `teleopHiveTips`, `gardenPieces`, `flowerPlacements`, `teleopNotes`.
- Endgame: `finalPark`, `stopped`.
- Reliability: `reliabilityNotes`, `notes`.
- Lifecycle: `created`, `updated`, `submittedAt`.

`Seen` values are `Unknown`, `No`, `Yes`. Counts are optional non-negative integers up to 999.

## 6. Rules validation

`firebase/firestore.rules` enforces:

- Verified Google, password, or Apple account with an email present.
- Administrator-only promotion of an active teammate in `mentor`, `member`, `scout`, or `viewer`; self-promotion, unknown-role promotion, and member renaming are denied.
- Self-departure only by `active: false` plus `role: member`, so no privileged role label survives on an inactive member, and deletion of the caller's own membership index after deactivation (or in the same batch, never while the member is active).
- Owner read/delete of personal watchlist entries even after team revocation, so account cleanup can remove them.
- Active membership for every tenant read/write.
- Role gates: writer vs coordinator.
- Record envelope shape, doc-ID derivation, revision uniqueness, prior revision match, immutable authorship, and immutable kind.
- Per-kind payload fields and limits.
- Match identity consistency.
- Inventory and stock-history atomicity.
- Assignment must reference an active member.
- Chat sender/text/link/time constraints.
- Invite role/email binding and atomic membership + index write; active administrators can list a team's invites and coordinators can delete them for own-invite and unaided-team cleanup.
- Announcement acknowledgement only when requested.
- Reports: one per reporter per message, cannot report own message, coordinator-only review.
- Votes: one doc per idea/user, cannot vote on a deleted idea.
- Season rollover increments by one and pairs with history.
- Shortlists: coordinator-only, at most 10 unique teams, previous order must match the prior teams order.
- Scrimmage rounds: coordinator-only, disjoint teams, known members, scores required when complete.
- Finance collection split: `financeKind(kind)` covers `budget`, `financeEntry`, `purchase`. These kinds live in `financeRecords`, readable and writable only by coordinators (`admin` or `mentor`). `records` rejects finance kinds on create and update, and direct `get` of a legacy finance document in `records` by a non-coordinator is denied. The client starts the `financeRecords` listener only for coordinators and removes cached finance state for other roles.
- Budget categories and meeting minutes: coordinator-only, validated field whitelists, integer cents and season bounds.
- Finance entries: integer cents, amount > 0, paid <= amount, and an approved/paid/received balance must carry a valid approver. `validApprover` accepts the acting coordinator, another active coordinator, or the approver preserved on the existing record; arbitrary user IDs are rejected. All finance writes are coordinator-only.
- Purchase requests: coordinator-only; approval, ordering, receipt and deletion require a coordinator. `expenseID` is an optional UUID limited to `received`/`canceled` and prevents recording the same received expense twice.
- Part plan lines: writers (admin, mentor, member, scout) may maintain required/on-hand counts and unit cost; viewers read; there is no reservation or automatic stock mutation.
- Meeting minutes: readable by active members; create/update/delete coordinator-only.

Account deletion does not remove team-owned records. It deactivates the member document with `role: member`, deletes the account's membership index, removes the account's personal watchlist, deletes the caller's own invite in teams they administer, and cancels active invitations in a team left with no administrator. The display name remains as roster history; member documents do not store email addresses, while other inactive invitation documents still contain the invited address. The client enforces the sole-administrator handoff and invite cancellation because rules cannot count active administrators.

The rules are tested in the emulator; they are the security boundary, not the UI. The 2.0 source suite has **176 passing tests** (14 collaboration tests plus 162 edge-case tests), including coordinator-only finance reads and writes, any-team creation, invite acceptance with Google and email/password sessions, active-member role preservation, revoke/re-invite/rejoin, many-member teams, multi-team isolation, role changes, finance bounds, part plan and meeting roles and restore routing. See [`operations.md`](operations.md) for the money model and permission matrix.

## 7. Limits

| Item | Limit |
|---|---|
| Record payload | 60,000 bytes local; 30 top-level keys |
| Record key | 240 characters |
| Message | 4,000 characters |
| Message link | 500 characters, HTTPS only |
| Chat page | 40 messages |
| Stock history | 25 latest |
| Shortlist | 10 unique teams |
| Match count field | 0–999 |
| Scrimmage score | 0–9999 |
| Practice duration | 0–3,600 seconds |
| Checklist | 1–20 items |
| Pit text fields | 4,000 characters |
| Announcement page | latest 10 |

## 8. Indexes

`firebase/firestore.indexes.json` contains no composite indexes. Firestore's automatic single-field indexes serve every query:

- Chat ordered by `createdAt` descending (verified live on 2026-12-17; the former `messages` composite index was rejected by Firestore as unnecessary).
- Announcements ordered by `createdAt`.
- Stock changes ordered by `createdAt` descending.
- Votes filtered by `active`.
- Members filtered by `active`.
- Reports filtered by `status`.

There is no composite index to deploy: chat's single-field `createdAt` ordering uses the automatic index. On `wild-circuits-team-hub` the rules and the `records.data` field override were applied through the Firestore API on 2026-12-17, and a live chat message post plus ordered query succeeded. The emulator still does not enforce index configuration.

`fieldOverrides` disables indexing on `records.data`, a free-form map that should not be indexed as a unit. This override is applied on `wild-circuits-team-hub`.

## 9. Versioning and migration

- Record payloads are `Codable` structs; unknown fields are ignored on decode.
- `SharedRecord.apply` is idempotent for inserts/updates and handles deletions.
- Unreadable records are skipped and surfaced as "Some team records could not be displayed by this version" rather than crashing the workspace.
- `schemaVersion` in match reports identifies the game form.
- There is no destructive schema migration in the app. Old SwiftData stores remain readable; remote data needs an explicit migration.

## 10. Known schema gaps

- No shared film collection or Storage rules.
- No separate rulebook, document or robot-revision revision-history collections.
- Legacy finance documents written into `records` before 2.0 must be migrated out; Firestore list rules cannot filter a collection by kind. New rules block finance creates/updates in `records` and direct non-coordinator reads.
- No App Check enforcement.
- No pagination for the whole `records` or `financeRecords` listener; it loads the team's record set.
- League/division fields are not stored as structured metadata.
