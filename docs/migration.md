# Migration and Legacy Data

## 1. Two different systems

| | `absingh-code/app` | `absingh-code/FTCTeamHub` (this release) |
|---|---|---|
| Bundle ID | `com.ftcteamhub.app` | `com.wildcircuits36611.teamhub` |
| Firebase project | Separate project registered to the older bundle | `wild-circuits-team-hub-20fc8` |
| Swift source | 46 files, 9,518 lines, nested under `FTCTeamHub/` | 60 files, 12,051 lines |
| Remote schema | Root-level collections | Tenant `workspaces/{teamId}` |
| AI | Gemini/cloud assistant | On-device only |
| Reset behavior | Destructive reset managers/triggers and cloud wipe service | No destructive reset in shipping UI |
| CI | Build workflow | Four-job build/test/rules pipeline |

The two Firebase registrations are not interchangeable. The older plist belongs to a different project and uses root collections. Copying it into this build would point Google sign-in and Firestore at the wrong project and would not satisfy these rules. Do not merge the plists.

The older app's destructive reset code was deliberately not carried. A misfired reset in a shared team workspace is unrecoverable without a backup.

## 2. What data exists where

| Data | Where it lives | Exported by the app? |
|---|---|---|
| Tasks, notes, ideas, inventory, team events | Old SwiftData store and/or old Firestore root | Yes, as raw legacy JSON |
| Legacy match scouting | Old `ScoutingRecord` store | Yes, under `legacyScouting` |
| Local contact labels | Old `AppUser` store | Yes, as `localContacts` (name/role only) |
| Pit reports, assignments, issues, checklists, match plans | Old current schema store | Yes, as `records` |
| Google credentials/tokens | Firebase SDK/keychain | Never |
| Chat, announcements, votes | Old Firestore root | Not part of the SwiftData export; migrate from Firestore with an admin review |
| Film/video | Device only | Never uploaded; not in the export |
| Watchlist | Per-account Firestore docs | Not in the workspace handoff export |
| Practice/scrimmage | New schema only | Included in the workspace handoff export when present |

## 3. Local SwiftData legacy store

`WorkspaceStore` recognizes two legacy locations:

- `Application Support/Workspaces/<SHA-256(uid)>.store` — per-account store.
- The original SwiftData default store, adopted only when every authored record belongs to the same UID (`legacyBelongsTo`).

`WorkspaceStore.openOwnedArchive(googleID:)` opens these read-only. It never writes to the legacy store.

To export:

1. Sign in on the original device with the Google account that owns the store.
2. Open **Settings → Legacy records → Export Previous Workspace**.
3. Save/share the JSON.

The export is:

```json
{
  "format": 1,
  "dateEncoding": "seconds since 2001-01-01T00:00:00Z",
  "records": [{ "kind": "task", "key": "…", "data": { … } }],
  "legacyScouting": [ … ],
  "localContacts": [ … ]
}
```

This is a **review archive**, not an import file. It has no `revision`, `actor`, or `schemaVersion` envelope, and it includes raw legacy scouting fields. It cannot be passed directly to `restore-workspace.mjs`, which requires the handoff format below.

## 4. Team handoff archive

A lead can export confirmed team records from **Hub → Team → Season & Handoff**:

```json
{
  "format": "Wild Circuits Team Hub workspace",
  "schemaVersion": 1,
  "workspace": "wild-circuits-36611",
  "teamNumber": 36611,
  "exportedAt": "2026-12-06T…",
  "recordDates": "seconds since 2001-01-01T00:00:00Z",
  "media": "Video clips are stored in the importing member’s on-device library.",
  "records": [
    {
      "id": "task:…",
      "kind": "task",
      "key": "…",
      "author": "<uid>",
      "actor": "<uid>",
      "revision": "<uuid>",
      "data": { … }
    }
  ]
}
```

Only non-deleted records the exporter can read are included. Private drafts, verification contacts, watchlists, local film, chat, and credentials are excluded by design.

## 5. Emulator restore rehearsal

`firebase/restore-workspace.mjs` is a review and dry-run tool for a **local emulator**, not a production importer.

```bash
# Start the emulator and a target workspace first.
export FIRESTORE_EMULATOR_HOST=127.0.0.1:8080
node firebase/restore-workspace.mjs backup.json target-workspace
node firebase/restore-workspace.mjs backup.json target-workspace --apply
```

Rules:

- The target must exist and have the same `number` as the archive.
- The target must be a different workspace ID from the source.
- It reports `incoming`, `new`, `alreadyRestored`, `conflicts`, `written`.
- It refuses to apply when any revision conflict exists.
- It writes only new records, in 100-record transactions, after re-checking that they still do not exist.
- It runs with rules disabled inside the emulator test environment. That is appropriate for a rehearsal and unacceptable for production.

## 6. Production migration outline

This was **not** performed. If the team decides to migrate the old project's data:

1. **Freeze writes** to the old app and take a full Firestore export plus device-store copies.
2. **Inventory** every collection and record type. Do not migrate what nobody used.
3. **Map identities.** Resolve each old author/roster ID to a verified Firebase UID. Never guess; unmatched records go to an exception list.
4. **Create the target tenant**: `workspaces/{teamId}` with `name` and `number`, `members/{uid}` for each verified person, and `workspaceUsers/{uid}/memberships/{teamId}`.
5. **Transform** old records into the envelope: `kind`, `key`, stable ID, `author`, `actor`, `revision` (new UUID), `prior` (empty for a new doc), `deleted: false`, `data` matching the current payload shape, `updatedAt` server timestamp.
6. **Preserve provenance**: keep the original timestamp inside `data` where the payload has one; write a migration note with source collection, original ID, and operator.
7. **Dry run** on staging. Compare counts, totals, and random samples with the old app.
8. **Apply in batches** with a recorded batch ID and the ability to delete that batch.
9. **Validate** membership, task assignments, inventory totals, scouting duplicates, and chat authorship.
10. **Roll back** by deleting the migration batch or restoring the pre-migration export; keep the old system read-only until sign-off.

Never write directly to production with the emulator script. A production importer needs Admin SDK credentials, an audited operator, and a backup, none of which belong in this repository or app.

## 6b. Moving pre-2.0 finance documents out of `records`

Version 2.0 moved the finance kinds (`budget`, `financeEntry`, `purchase`) out of
`workspaces/{team}/records` into `workspaces/{team}/financeRecords`. Rules now
reject finance creates and updates in `records`, deny non-coordinator direct
`get` of a legacy finance document there, and allow reads/writes of the new
collection only for active `admin` and `mentor` accounts. Team Handoff export
reads both collections and `restore-workspace.mjs` writes each kind to its
current collection.

Firestore cannot filter a collection `list` by document kind, so the shared
`records` listener would still return any pre-2.0 finance documents left in
`records` to active members. Before relying on finance confidentiality for an
existing team, a coordinator should run a one-time, backed-up migration:

1. Export the team workspace and take a Firestore backup.
2. Read documents in `workspaces/{team}/records` whose envelope `kind` is
   `budget`, `financeEntry` or `purchase`.
3. Copy each document unchanged (same envelope, revision, `data`) into
   `workspaces/{team}/financeRecords/{kind}:{key}` with the Admin SDK. Skip
   documents that already exist in `financeRecords` with the same revision and
   list any conflicts for review.
4. Verify counts and totals in the coordinator Finance screens.
5. Delete the legacy finance documents from `records` only after verification.
6. Confirm a non-coordinator device no longer lists any finance documents and
   that cached finance state has been purged on reopening the workspace.

This migration and the legacy-cleanup step are **not** automated in the app and
were not run on a live project.

## 7. Legacy scouting

The old `ScoutingRecord` is preserved for reading. New reports use `MatchObservation` with game-specific fields and a season schema version. Legacy reports:

- Are exported under `legacyScouting`.
- Are not silently converted into 2026 reports, because the field meanings differ.
- Can be reviewed and manually re-entered if the team wants them in the new coverage view.

## 8. Parity decisions

Deliberately not migrated/carried:

- Scoring simulator.
- Match timer.
- Sponsors and expenses.
- `InsightsEngine`.
- Live data tab.
- Gemini assistant.
- Destructive reset and cloud-wipe paths.

The first five are product-scope decisions documented in `docs/known-limitations.md`. Gemini and the reset paths are intentional removals required by the brief and safety.

## 9. Rollback

- **Local export only:** delete the exported file; the legacy store is untouched.
- **Emulator restore:** delete the emulator data directory; no real data is affected.
- **Production migration:** delete records written under the migration batch, or restore the pre-migration Firestore export, then re-point the old app at its original project. Do not attempt an in-place reverse transform.

## 10. Verification status

- Legacy store recognition and archive export: code-inspected, not run on an original device.
- Handoff export: code-inspected; no live export was produced.
- Restore script: covered by the repository's restore-conflict test, not run against a live project.
- Production migration: not performed.
