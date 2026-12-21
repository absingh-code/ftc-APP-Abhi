# Architecture

## 1. Shape of the app

Wild Circuits Team Hub is a single SwiftUI application target with no custom server. Firebase Authentication and Firestore provide identity and shared state; FTCScout provides public competition data; Apple frameworks provide film playback and on-device inference.

```
FTCTeamHubApp
└── ContentView (auth state switch)
    ├── AuthenticationView / VerifyEmailView / MembershipView
    └── MainTabView
        ├── TodayTabView
        ├── CompetitionTabView
        ├── ScoutTabView
        ├── TeamsTabView
        └── TeamTabView → WorkTabView / PitTabView / OperationsHubView
```

`MainTabView` injects three long-lived objects into the environment:

- `AuthenticationViewModel` — Firebase session, memberships, selected team, workspace lifecycle.
- `CompetitionWorkspace` — season, events, selected event, matches, standings, packet.
- `SharedWorkspace` — team records, chat, announcements, votes, roster, outbox, watchlist.

`SavedTeamsStore` is injected separately so the Teams tab and match surfaces share one watchlist.

## 2. Layers

| Layer | Files | Responsibility |
|---|---|---|
| App shell | `App/` | Launch, auth routing, tab composition, URL handling |
| Auth | `Core/Auth/` | Google/email/phone sign-in, verification, membership resolution, revocation |
| Domain models | `Core/Data/` | SwiftData entities, shared-record envelopes, practice/scrimmage models, portability |
| Design system | `Core/DesignSystem/` | Color, type, spacing, shared components |
| Network | `Core/Network/` | FTCScout REST/GraphQL actor, cache, decoding, errors |
| Features | `Features/` | Screen-level composition and user actions |
| Operations | `Core/Data/Operations*`, `Features/Operations/` | Finance, procurement, part plan and meetings; deterministic cents math and permissions |
| Shared utilities | `Shared/Utilities/` | CSV export |
| Firebase | `firebase/` | Rules, indexes, emulator seed, restore tool, tests |

There is no view model per screen by policy. Screens read the shared observable objects and own only local UI state. This keeps team state consistent across tabs and avoids duplicate listeners.

## 3. Authentication and membership

`AuthenticationViewModel` is `@MainActor @Observable`.

Google sign-in, email/password verification and Sign in with Apple are supported for verified accounts. Sign-in with Apple and account deletion are source-ready and not in the delivered 1.5 IPAs.

1. `restore()` attaches a Firebase auth-state listener once.
2. A signed-in Firebase user is mapped to an `AppUser`. Email accounts must be verified before membership resolution.
3. Membership is resolved from `workspaceUsers/{uid}/memberships`, then each tenant's `members/{uid}` document is read from the server.
4. A successful lookup is cached as a 12-hour membership snapshot. It is usable only after a confirmed server lookup, and is invalidated on sign-out or a detected role change. A coordinator workspace is never reopened from this cache: opening one requires a fresh online role check. Members, scouts and viewers may reopen cached non-finance records offline.
5. Selecting a team constructs `SharedWorkspace`, which opens the account/team-scoped SwiftData store and starts Firestore listeners.
6. A membership listener on the active tenant revokes access if the member document becomes inactive or its role changes.
7. Any verified account can create a new private workspace. `createTeam` writes the workspace (`createdBy`), the creator's `admin` member document and the membership index in one batch; rules reject claiming an existing workspace ID or a standalone workspace without its admin membership/index. Joining another team requires an invitation for the verified email plus the workspace code. Invitations are limited to `member`, `scout` and `viewer`; mentors are provisioned by trusted administration and administrators can promote an active teammate to `admin` from the Roster member screen.

Roles are `admin`, `mentor`, `member`, `scout`, `viewer`.

- `canEdit` = role is not `viewer`.
- `canCoordinate` = `admin` or `mentor`.
- Client checks are convenience; Firestore rules are authoritative.

Google sign-in uses `GoogleSignIn` and exchanges the Google credential with Firebase. Email uses Firebase Auth with a verification gate. Phone linking is optional and uses the Firebase phone provider with a reCAPTCHA callback scheme.

## 4. Shared workspace

`SharedWorkspace` is `@MainActor @Observable` and is the heart of collaboration.

### Listeners

- `records` — all non-finance team records, metadata changes included.
- `financeRecords` — budget, ledger and purchase records; started only when the active role is `admin` or `mentor`, because Firestore rules deny this collection to every other role.
- `members` — active roster.
- `announcements` — latest 10.
- `votes` — active votes.
- `settings/season` — active season.
- `messages` — newest 40, opened only when chat is on screen; older pages load on demand. The query orders only by `createdAt` DESC, which Firestore's automatic single-field index serves; no composite index is configured. A live post and ordered query were verified on `wild-circuits-team-hub` on 2026-12-17.

Each listener ignores cache-only and pending-write snapshots, so the UI does not briefly show stale server state as confirmed. A cache-only snapshot from any required collection clears the online state, and non-coordinators skip legacy finance kinds when projecting `records`.

### Save path

1. SwiftData `insertedModelsArray + changedModelsArray + deletedModelsArray` are captured.
2. `SharedRecord.capture` maps each model to a `SharedRecord` envelope and JSON payload. Unsubmitted match drafts are excluded.
3. Each pending write records its record ID, operation ID, prior server revision, deletion flag, timestamp, and optional chat fields.
4. The queue is written atomically to `outbox.json` before SwiftData saves. If the SwiftData save fails, the previous queue is restored.
5. `flush()` sends writes in order. Firestore transactions compare the prior revision, write the new revision, attribute the actor, and update server time.
6. On success the record is added to the confirmed snapshot and the queue entry is removed.
7. On a revision conflict the write is marked failed and the queue pauses for that record. The UI offers retry or discard; discard restores the last confirmed server value.
8. Chat writes use the pending operation ID as the document ID, making resend idempotent.

### Local projection

Each account/team pair gets a private folder containing:

- `workspace.store` — SwiftData projection.
- `outbox.json` — durable pending writes.
- `confirmed-records.json` — last confirmed record/revision map.
- `saved-teams.json` — watchlist snapshot.
- `chat-draft.txt` — composer draft.
- `memberships.json` — 12-hour membership snapshot (one level up).
- film library files and model cache.

Files use `.completeFileProtectionUntilFirstUserAuthentication` where written explicitly. Firestore's own cache is memory-only; the app's projection is the offline read path.

## 5. Competition data

`FTCScoutAPIClient` is an `actor` with a shared instance.

- REST base: `https://api.ftcscout.org/rest/v1`.
- GraphQL: `https://api.ftcscout.org/graphql`.
- Cache: one JSON file per request key under `Caches/FTCScout-v1`, keyed by SHA-256.
- Fresh TTL: 180 seconds.
- Stale threshold: 300 seconds or any fallback.
- Timeout: 10 seconds.
- Coalescing: identical in-flight requests share one `Task`.
- Retry: one retry for 429/5xx using `Retry-After` (0–3 s) or 0.8 s, and for timeout/connection-loss/cannot-connect after 650 ms.
- Fallback: a decode failure never falls back; a transport/HTTP failure returns the last decodable cache with `fallback: true` and its original timestamp.

`CompetitionWorkspace` owns season selection, the event list, selected event, matches, standings, names, packet state, and refresh policy. It is recreated per account/team scope, so one account's cached selection cannot leak into another's.

Identity is stable:

- `FTCEvent.id` = `season:CODE`.
- `MatchKey` = season, uppercase event code, provider match ID.
- Match report identity = `matchKey:team:author`.

## 6. Film and on-device assistant

`FilmLibrary` is account/team-scoped and local-only:

- Imports MOV/MP4/M4V through `fileImporter`, copies into the private folder, enforces 250 MB per file and 1 GB per library.
- Stores title, match/practice link, date, duration, and manual markers.
- Uses `AVPlayer` with saved-time seeking.

`LocalAssistant` has two capabilities:

- **Questions:** Apple Foundation Models `SystemLanguageModel` on iOS 26+, with instructions that restrict claims to supplied facts, treat facts as untrusted data, avoid student identification and invented measurements, and cap output at 400 tokens.
- **Film:** iOS 27 SDK compile path, three stills at 12%, 50%, and 88% of a 1–12 second segment, each reviewed by a fresh `LanguageModelSession` with a vision attachment. Output is one visible observation plus one practice check, with actual frame timestamps.

`MLXQuestionEngine` is an optional physical-device path:

- Qwen2.5-0.5B-Instruct-4bit, pinned revision `a5339a4131f135d0fdc6a5c8b5bbed2753bbe0f3`.
- Nine files downloaded over ephemeral HTTPS with progress and cancellation.
- Weights must be 278,064,920 bytes and SHA-256 `ddffab9cbc7bf6dde941c6724841eeca8981fcfa81ca20ff8efff1396326d153` before use.
- Requires at least 5 GB physical memory, at least 700 MB free space, and a physical device; disabled in the simulator.
- Unload releases the container; cache can be cleared from settings.

No inference request leaves the device. The only network calls in this path are model file downloads.

## 7. Security model

- Firestore rules require a verified Google, password or Apple account with an email claim.
- Membership is checked by reading `workspaces/{team}/members/{uid}` and requiring `active == true`.
- Writers are admin/mentor/member/scout; viewers are read-only.
- Coordinators (admin/mentor) are required for invitations, finance reads/writes, moderation, season rollover, announcements, and shortlist edits.
- Any verified account may create a brand-new workspace atomically and becomes its first `admin`; an existing workspace ID cannot be claimed.
- Record writes validate kind, key shape, payload fields, authorship, revisions, and per-kind limits.
- Inventory quantity changes and their history documents commit in one transaction.
- Chat validates sender, text length, timestamp, and HTTPS link shape.
- Invitations bind the invited email, role, and an atomic membership/index write; the invite is deactivated in the same transaction.
- No service account, admin credential, or private key is in the app or repository.
- No destructive reset path exists in the shipping UI.

## 8. Concurrency

- UI and shared state: `@MainActor`.
- FTCScout: `actor`, so cache and in-flight task dictionaries are serialized.
- Firestore callbacks hop to `@MainActor` before touching state.
- Listener callbacks guard `running` and identity before applying snapshots, preventing writes from a stopped workspace.
- `Task.checkCancellation()` is used in model download, film frame extraction, and assistant calls.

## 9. Build and dependency graph

- `project.yml` is the source of truth; `xcodegen generate` creates the Xcode project.
- Swift Package Manager pins Firebase 12.6.0, GoogleSignIn 9.0.0, MLX 0.31.6, MLXLM 2.31.3.
- `Resources/GoogleService-Info.plist` contains public Firebase client identifiers for the live `wild-circuits-team-hub` project and is committed so local builds work without setup. CI can override it from a secret. Private keys and signing assets are never committed.
- `scripts/configure-firebase.py` validates the plist and injects the reversed client ID into the built Info.plist.
- The unsigned archive disables code signing; the signed script enables it with a team ID and export options.

## 10. Test architecture

| Layer | What it covers |
|---|---|
| Unit tests (18) | Toast, scout feed, cached API, membership snapshots, legacy decoding, match identity, practice math, CSV, shortlist revision, finance/operations math and record round trips, etc. |
| Native integration (1) | Two Firebase iOS SDK clients, shared records, durable outbox replay after relaunch. |
| UI smoke (10) | Launch, sign-in states, tab navigation, scouting, watchlist, brief, practice, issues, chat, settings. |
| Rules/collaboration (176) | 14 collaboration tests plus 162 edge-case tests: workspace creation and duplicate-code rejection, email-bound invite acceptance and workspace code, real Auth emulator Google and email/password sessions, unverified denial, no role downgrade for an active member, revoke/re-invite/rejoin, many-member teams, multi-team isolation, coordinator-only finance reads/writes, finance validation bounds and approver preservation, part plan/meeting roles and restore routing. |

The simulator suite runs against seeded fixtures with `--ui-testing-*` arguments, so it does not need a live account. The Firebase suite uses synthetic emulator identities.

## 11. Operations

Operations is a normal workspace domain, not a second data store.

- `BudgetCategory`, `FinanceEntry`, `PurchaseRequest`, `PartPlanLine` and `TeamMeeting` are SwiftData `@Model` entities added to `WorkspaceStore.current`.
- `SharedRecord.capture` maps each to a `SharedRecordKind` (`budget`, `financeEntry`, `purchase`, `bomLine`, `meeting`). The existing `SharedWorkspace` outbox, revision compare-and-set, retry and projection therefore apply without a second sync path.
- `OperationsMath.summary` is a pure function over the current records. Approved-but-unpaid expenses are commitments; only `paidCents` counts as spend; canceled records leave every total. Money is integer cents.
- The screens are `OperationsHubView`, `FinanceOverviewView`, `FinanceEntryEditor`, `FinanceCategoryEditor`, `ProcurementView`, `PurchaseEditor`, `PartPlanView`, `PartPlanEditor`, `MeetingsView` and `MeetingEditor`.
- Home reads the same `@Query` results for its compact Operations panel; Hub links to the overview. There is no duplicate listener.
- A received purchase can create one paid `FinanceEntry`; `PurchaseRequest.expenseID` records that link and the UI cannot repeat it.
- The part plan is a typed plan. It does not reserve or mutate inventory; a shortage can create a submitted purchase request.

Permissions: finance/budget/purchase records live in `workspaces/{team}/financeRecords` and are readable and writable only by admins or mentors; rules reject finance kinds in `records`. Non-coordinators can read and edit part plan lines (viewers read-only) and read meeting minutes; only coordinators edit meetings. This is enforced in `financeFields`, `purchaseFields`, `budgetFields`, `partPlanFields`, `meetingFields` and the `coordinator(team)` checks, not by hiding buttons. Cached finance rows, snapshot entries and queued finance writes are purged when a non-coordinator opens a workspace.

## 12. Deliberate boundaries

- No custom backend: the team's Firebase project is the backend.
- No cloud AI: the assistant is Apple Foundation Models or local MLX.
- No shared video storage: film stays on the importing device.
- No silent data migration: legacy data is exported and reviewed.
- No bank, payment processor or automatic ordering: Operations records decisions and manual status changes in USD.
- No rulebook ingestion: the assistant still has no official manual index. Finance, procurement, part plan and meetings are implemented; a full robot-revision workspace, outreach, document library, rule library and PDF reports remain open and are listed in `known-limitations.md`.
