> **Archived app overview.** This is the 2.0 source README from the pre-portfolio layout, kept for reference. The repository root README is the engineering portfolio landing page; relative links here resolve from `docs/`.

# Wild Circuits Team Hub

Native SwiftUI app for FIRST Tech Challenge on iOS 17 or later. The source tree is version 2.0, build 11; the checked-in IPAs remain version 1.5, build 10, and do not contain the 2.0 work. The shared workspace requires Firebase Authentication and an active team membership. Wild Circuits is FTC team 36611. [FTCScout team record](https://api.ftcscout.org/rest/v1/teams/36611) · [FIRST team page](https://ftc-events.firstinspires.org/team/36611)

**Unsigned release:** [Xcode 27 build](../release/FTCTeamHub-1.5-10-xcode27-unsigned.ipa) (primary) and [Xcode 26 compatibility build](../release/FTCTeamHub-1.5-10-xcode26-unsigned.ipa). Both are real arm64 device archives built from `bc05ca7` by [CI run 47477616515](https://github.com/absingh-code/FTCTeamHub/actions/runs/47477616515). Checksums, verification evidence, the 57-section requirement matrix, and known gaps are in [`docs/`](../docs/README.md).

## 2.0 source work

- **Operations** adds a real season back office: budget categories and a ledger with integer-cent arithmetic, approved commitments and partial payment, purchase requests with a request-linked received-expense action, a part plan by robot revision with shortage cost, and meetings with agenda, minutes, decisions, voluntary attendance and a follow-up task. Home and Hub show finance details only to administrators and mentors; other roles see part shortages, the next meeting and a restricted-finance notice. See [`docs/operations.md`](../docs/operations.md).
- **Finance privacy** — `budget`, `financeEntry` and `purchase` live in a coordinator-only `financeRecords` collection with rules-enforced read/write checks. Non-coordinators never start that listener, and cached finance rows, snapshot entries and pending finance writes are purged from the device store when they open a workspace. Finance CSV export and Team Handoff (which now includes finance records) are coordinator-only. Legacy finance documents written to `records` before 2.0 must be migrated; see [`docs/operations.md`](../docs/operations.md).
- **Any-team onboarding** — any verified signed-in account can create a new private workspace and becomes its first administrator in one atomic batch (workspace, admin membership and membership index). Existing workspace IDs cannot be claimed. Teammates join by accepting an email-bound invitation with the workspace code; invitations support member, scout and viewer roles, and administrators can promote an active teammate to admin from the Roster member screen.
- **Shared records and verification** use the existing workspace envelope, offline outbox, revision checks and Firestore rules. The emulator suite is now **174/174 passing** (14 collaboration tests plus 160 edge-case tests covering workspace creation, invites/Google sessions, 17-member teams, multi-team isolation, role and outsider denial, finance validation, restore routing, and more).
- **Editorial Console UI** rebuilds the most-used surfaces: a compressed match block and real start time on Home, a grouped Hub directory with a team masthead, and Operations screens built from hairlines, figures and rules rather than stacked cards. The design is documented in [`docs/design-system.md`](../docs/design-system.md).
- **Not shipped:** no 2.0 archive, screenshot, VoiceOver pass or device run was produced on this Windows host. Use macOS/Xcode to build, capture and test before treating 2.0 as delivered.

## 1.5 release candidate

- Home, Events, Scout, Teams and Hub support match briefing, event following, results, scouting, public team lookup and a personal watchlist. Team leads can edit an event's separate alliance shortlist. Revision checks prevent overwriting a teammate's intervening edit. The preceding order can be restored in the shortlist editor.
- Prepare for Offline saves the schedule, available team names and standings, and your open scouting assignments. The Shareable Schedule preview includes public schedule data and its preparation time. The brief shows the source and retrieval time. Event-time exports use the venue time zone if the provider supplies one.
- A restored account can reopen its own downloaded workspace during a connection failure for up to 12 hours after the last confirmed membership lookup. Coordinator workspaces require a fresh online role check before opening, so cached finance data is not reopened offline. Firestore checks active membership on remote access and checks revisions before acknowledging queued edits. Sign-out and detected role changes invalidate the membership snapshot. Verify venue conditions and revocation catch-up on authorized phones before rollout.
- Practice Lab keeps trials tied to a session and robot revision. Finished attempts drive the success count and median duration. A failed trial can link to a normal robot issue and repair. Scrimmage rounds have their own schedule, assignments and internal scores. Announcements can request a deliberate acknowledgement. Leads can review flagged chat messages and document an action.
- Match Film imports MOV, MP4 and M4V files up to 250 MB each with a 1 GB local library limit. Clips and manual markers stay within the importing account's workspace on that device. The native player seeks to saved timestamps.
- Local Assistant uses Apple Foundation Models' system model. General questions and explicitly selected FTCScout schedule context require a compatible iPhone with Apple Intelligence and iOS 26 or later. Film review requires an Xcode 27 build and iOS 27. It samples three frames and returns actual frame timestamps. CI builds both the Xcode 26 compatibility archive and the Xcode 27 vision-capable archive. Physical airplane-mode and performance testing is pending. [Apple on-device model](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel) · [Apple on-device image prompts](https://developer.apple.com/documentation/foundationmodels/analyzing-images-with-multimodal-prompting)
- Team Handoff previews season rollover and exports confirmed records as versioned JSON. Verification contacts, private watchlists, local drafts, chat and video files are outside that export. `firebase/restore-workspace.mjs` previews adds, repeats and revision conflicts on the local emulator. It requires an explicit `--apply` to add records to a separate workspace with the same team number. A live ownership or data transfer still needs a team-admin migration with reviewed UID mapping and backups.

## Feature parity and verification

The baseline is PR #1 at `9aa2fce`. It added competition and pit workflows, a dual-appearance design system, account-scoped SwiftData stores and reproducible iOS CI. The default branch at `c9c98b1` was inspected for regressions and the original model and feature behavior. The team-provided repository at `4aa3c13` was inspected for its app asset, existing back end and independent data model. [Original app](https://github.com/absingh-code/FTCTeamHub/tree/c9c98b16e0effbca3efc8a35422b993f7f09c3d1) · [Previous upgrade](https://github.com/absingh-code/FTCTeamHub/pull/1) · [Team reference](https://github.com/FTC-wildcircuits/FTC-2026-2027/tree/4aa3c130ed878f46e53eb0acc1d6164d5e0d9615)

| Feature | Original behavior | Previous upgrade behavior | 1.5 implementation and verification |
| --- | --- | --- | --- |
| Identity | Google SDK mapped an iOS account to a local profile. Plist used OAuth placeholders. | Optional Google profile with separate local store. Device workspace was offered at sign-in. | Firebase credential exchange, session listener, account switching via sign-out and Google-branded login. Live Google exchange and restoration require the configured iOS client. Auth emulator checks use two independent SDK identities with mock provider credentials. |
| Team and roster | Local SwiftData roster list. No verified membership. | Local contacts and settings. | Active memberships, invite acceptance, roles, roster, team selection and revocation. Firestore rules and invitation batches exercised in the emulator. |
| Chat | Placeholder conversation backed by an in-memory array. | Chat removed. | Team conversation with server timestamps, newest-page listener, older-page cursor, durable outbox, composer and retry. Emulator confirms delivery between distinct identities and denies spoofed sender, viewer writes and revoked access. |
| Announcements | Missing. | Missing. | Coordinator-only posts with optional HTTPS resources. Latest post appears on Today. Emulator checks role restrictions. |
| Today | Local tasks, upcoming team events, inventory alerts. | Added active event, next match, readiness and critical issues. | Uses team-scoped records and actual team number. Added team entry, announcement and sync state. Populated simulator fixtures cover layout. |
| Tasks | Local statuses, assignment IDs and notes. | Search, priority, deadlines and local contacts. | Real roster assignment, shared task statuses and existing filters. Two emulator sessions covered bidirectional edits, stale revision denial and offline replay. |
| Engineering notebook | Local entries and templates. | Expanded decision, test, meeting, outreach and resource templates. | Existing templates and search on shared records. Structured robot configuration and autonomous trial libraries are deferred. |
| Ideas | Local vote tally could be incremented repeatedly. | Local counter remained. | Per-member vote document with reversible vote and independent concurrent voters. Rule tests cover vote ownership. |
| Inventory | Local stock, thresholds, maintenance and QR placeholder. | Search, location, editable counts and maintenance status. | Shared item, atomic attributed quantity changes and searchable stock. Emulator validates paired inventory history. QR labels, scanning and battery history are implemented. Loan tracking and packing assignments remain deferred. |
| Competition | Basic FTCScout team and event queries. | Added rankings, schedules, profiles, match results, comparisons and caching. | Preserves those views and connects historical event participation to rankings, matches and teams. Match detail includes available alliance breakdowns and profiles. |
| Scouting and export | Local reports and CSV. | BIOBUZZ schema, local drafts, submission, pit reports and CSV. | Private drafts, shared submissions and corrections, pit reports and CSV. Stable keys include match, team and scout. Rule tests cover duplicates, invalid counts and authorization. |
| Scouting coordination | Missing. | Self-assignment with coverage gaps. | Team assignments and coordinator roster selection from a match. Coverage and report state read the shared records. Dedicated coordinator review and observation adjudication are deferred. |
| Strategy | Missing. | Local match plan, auto notes and partner pit observations. | Shared match plan and linked match/issues. Ranked pick lists, watchlists and dedicated debrief templates are deferred. |
| Pit workflow | Local maintenance status. | Issue resolution and separate editable readiness runs. | Shared issue owners and readiness records, existing state machine and linked matches. Simulator smoke tests exercise issue resolution and separate readiness runs. |
| Appearance | Dark mode only. | Light, dark and system with shared SwiftUI tokens. | Refined team entry and navigation, distinct login/chat/profile/scouting layouts and fixture-only screenshot paths. |
| Data recovery | SwiftData default store. | One store per Google subject or device-only workspace. | Existing stores remain in place. A verified owner can export a previous account store as JSON from Settings. Existing remote data requires an explicit migration. |

## Configure Google and Firebase

The team reference app uses the bundle ID `com.ftcteamhub.app` and has a Firebase registration plist. Its checked-in plist lacks both `CLIENT_ID` and `REVERSED_CLIENT_ID`. Its existing sync service uses root-level collections and a separate local account schema. Verify or migrate applicable team data before switching clients. [Team Firebase setup](https://github.com/FTC-wildcircuits/FTC-2026-2027/blob/main/FIREBASE_SETUP.md)

1. In a staging Firebase project, register the Apple app with bundle ID `com.wildcircuits36611.teamhub`. Enable **Authentication → Sign-in method → Google** and select its support email. Download a fresh iOS `GoogleService-Info.plist`. Confirm the iOS OAuth client and reversed scheme appear in it. [Firebase Google setup for Apple platforms](https://firebase.google.com/docs/auth/ios/google-signin)
2. Place the plist at the gitignored `Resources/GoogleService-Info.plist` locally. For the archive workflow, add its base64 encoding as the repository Actions secret `FTCTEAMHUB_FIREBASE_PLIST_BASE64`. The configure script validates the IDs and injects the callback scheme into the build copy of Info.plist. Generate or archive from a clean checkout.
3. Create Firestore in the target staging project and deploy the checked-in rules and indexes: `firebase deploy --only firestore:rules,firestore:indexes`. The `messages` composite index is configured for chat; Firestore requires it for the two-field order, and the emulator does not prove it exists. Verify chat on staging after deployment. Review existing uses of the project's Firestore rules before replacing them. The included rules authorize the new workspace namespace. The prior reference app uses other collections.
4. Launch the configured build and sign in with the intended initial mentor's Google account. Use its Firebase UID for a trusted setup operation. Create these documents with the Firebase Admin SDK or Firebase Console.

| Document | Fields |
| --- | --- |
| `workspaces/{workspaceID}` | `name` string `Wild Circuits`, `number` integer `36611` |
| `workspaces/{workspaceID}/members/{firebaseUID}` | `name` string, `role` string `admin`, `active` boolean `true`, `joinedAt` timestamp |
| `workspaceUsers/{firebaseUID}/memberships/{workspaceID}` | `joinedAt` timestamp |

Choose a lowercase workspace ID using letters, digits and hyphens, 4 to 64 characters. The workspace code helps users find an invitation. Access requires a matching verified email and a successful atomic membership write. Any verified signed-in user can also create a new team workspace from the app’s Team Access screen and becomes its first administrator. Administrators and mentors can invite members, scouts and viewers. The mentor role and other privileged provisioning use trusted administration; an administrator can promote an active teammate to admin.

For email onboarding, enable **Email/Password** in Firebase Authentication and configure the **Email address verification** and **Password reset** templates. Enable email-enumeration protection and check the project's password policy. The Firebase-hosted verification page handles the link, including openings on another device. On returning to the app, the verification screen reloads the account and refreshes its Firebase token. Account deletion is implemented in source but is not in the delivered build; complete the signed rebuild, live-account matrix, and distribution review before enabling public account creation in production. [Firebase password accounts](https://firebase.google.com/docs/auth/ios/password-auth) · [Firebase user management](https://firebase.google.com/docs/auth/ios/manage-users)

For **Sign in with Apple** in a new build, enable the Sign in with Apple capability for `com.wildcircuits36611.teamhub`, regenerate the provisioning profile with that capability, and enable the **Apple** provider in Firebase Authentication using a Service ID, Team ID, Key ID, OAuth code flow, and private key held outside this repository. The app already contains the entitlement files, official Apple button, hashed-nonce exchange, reauthentication, and deletion flow, including active-invite cancellation when a sole administrator leaves and a local-cleanup retry journal, but the delivered `1.5 (10)` IPAs predate them. The unsigned IPA cannot complete Apple sign-in because it cannot embed the entitlement; use a signed build with the capability for testing. Deploy the updated `firestore.rules` before testing, then run the live-account matrix in [`docs/account-lifecycle.md`](../docs/account-lifecycle.md). Account deletion is implemented in source with a sole-administrator handoff; Apple access is revoked through Firebase when deletion uses Apple confirmation, and the app shows manual removal instructions if that call cannot complete.

For optional phone verification in staging, enable **Phone** in Firebase Authentication, configure the SMS region policy and use Firebase test numbers. Set `FTCTEAMHUB_FIREBASE_PHONE_CALLBACK_SCHEME` to the **Encoded App ID** for this iOS app in Firebase Project Settings. The build script inserts the reCAPTCHA callback. For APNs app verification, enable Push Notifications and the Remote notifications and Background fetch modes in the authorized Xcode signing setup, then upload the APNs key to the Firebase project's Cloud Messaging configuration. Check reCAPTCHA fallback on a device with background refresh disabled. The UI links the verified number to the current Firebase UID after a recent login. [Firebase phone verification setup](https://firebase.google.com/docs/auth/ios/phone-auth)

Take the staged build through sign-in, restoration, membership, chat, shared tasks, scouting submission, reconnection and revocation with two real Google accounts before rollout. Cross-device evidence from the emulator covers SDK and rules behavior with synthetic identities.

## Shared storage and migration

- Firestore is authoritative for team records, roster, votes and chat. The iOS projection and outgoing queue are scoped by Firebase project, account and team. Firestore's client cache is memory-only. Protected local snapshots support limited offline reopening under the same restored account.
- The durable queue writes one operation ID before confirming a local write. Firestore checks record revisions, attributes the actor and timestamps updates. Inventory quantity changes and history commit together. Chat uses stable IDs for resend. A revision conflict pauses writes to that record. Sync shows retry and discard controls.
- Unsubmitted match reports are private SwiftData drafts, and the previously shared revision remains visible to teammates during a correction. Outgoing records and drafts persist through a restart. First access requires connectivity to check membership. Chat history loads in pages of 40 and stock history shows the latest 25 changes.
- To recover a previous Google-scoped local store, use **Settings → Legacy records → Export Previous Workspace** while signed in with that Google account on the original device. The JSON includes records and drafts, legacy scouting fields and local contact labels. It omits credentials. A single-account original store is recognized only when ownership can be established. The device-only store has no verified account owner and needs an explicitly reviewed migration from the original device.
- For the team reference back end, first take an administrator backup and inventory which records were actually written. Resolve each prior roster ID to a verified Firebase UID. Preserve source IDs, event/season, authorship and original dates where they can be established. Review and import as an administrator into the new tenant. Exclude password hashes, tokens and unverifiable membership fields. Legacy root data is not imported by the app.
- Validate imported totals and task assignments with real members before adoption. Keep the old database export and scope change separate from any rollback of the new iOS binary.

## Native design and public FTC data

The app uses native navigation, type, accessibility settings and appearance, with a compact team mark and restrained accent. Reminders' grouped work lists informed task filters. Messages informed the bottom composer and inline retry. Apple Sports informed the transition from a compact score row to a match detail. Apple's data-entry guidance informed grouped scouting controls and review before submission. The Mobbin public index was available, and individual screens were unavailable for review. The app mark matches the supplied team's app asset byte for byte. [Reminders lists](https://support.apple.com/en-mide/guide/iphone/iph2c6cf708e/ios) · [Messages conversations](https://support.apple.com/guide/iphone/send-and-reply-to-messages-iph82fb73ba3/26/ios/26) · [Apple Sports schedules and scores](https://support.apple.com/en-au/guide/apple-sports-app/apd5a38547d1/web) · [Apple data entry](https://developer.apple.com/design/human-interface-guidelines/entering-data) · [Mobbin iOS index](https://mobbin.com/discover/apps/ios) · [Team-owned app icon](https://github.com/FTC-wildcircuits/FTC-2026-2027/tree/main/FTCTeamHub/Assets.xcassets/AppIcon.appiconset)

FTCScout is the public provider. REST covers team identity, event matches and participation, and GraphQL covers connected event and roster queries. Identity keys use team number, provider season start year, uppercase event code and match ID. Match breakdowns are alliance totals and OPR is an external estimate. Scouting observations have their own source, sample and season. Failed refresh may use previously fetched public data with a fetch date. FIRST's API requires a username/token and has use restrictions, so this client uses FTCScout with no embedded FIRST credentials. The BIOBUZZ form follows the current FIRST game manual and preserves its schema identifier. [FTCScout API](https://ftcscout.org/api) · [FIRST API policy](https://ftc-events.firstinspires.org/services/API) · [BIOBUZZ game details](https://ftc-resources.firstinspires.org/ftc/game/manual-10)

## Build and verify

macOS with Xcode and XcodeGen is required for the native build. **Windows cannot run Xcode or produce a signed IPA**; see [`docs/signed-build.md`](../docs/signed-build.md) for the verified configuration, paid-account/Apple-capability requirements, and exact Xcode archive/export steps.

```bash
python3 scripts/swift-sanity.py
python3 scripts/configure-firebase.py
xcodegen generate
bash scripts/test-ios.sh
bash scripts/build-unsigned-ipa.sh
```

Verify a delivered package without macOS:

```bash
(cd release && sha256sum -c SHA256SUMS.txt)
python3 scripts/verify-ipa.py release/*.ipa
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py
```

The unsigned archive workflow provides the IPA, SHA-256 digest, build log and commit identity. The simulator workflow exports screenshots from isolated debug fixtures. An unsigned IPA requires appropriate signing and provisioning for a normal iPhone.

For a private, signed iPhone build from a clean checkout, follow [`docs/signed-build.md`](../docs/signed-build.md) or run `scripts/build-signed-ipa.sh` on an authorized signing Mac. Supply `FTCTEAMHUB_APPLE_TEAM_ID`, an absolute `FTCTEAMHUB_EXPORT_OPTIONS_PLIST` path and the authorized Firebase plist. The keychain must contain a valid identity with provisioning for `com.wildcircuits36611.teamhub`; the paid-program App ID must have Sign in with Apple enabled. The script exports locally and records the bundle ID, signature, team, entitlement, digest and source revision. [Apple provisioning profiles](https://developer.apple.com/documentation/technotes/tn3125-inside-code-signing-provisioning-profiles)

Run the rule and cross-session tests with the Firebase emulators.

```bash
pnpm --dir firebase install --frozen-lockfile --ignore-scripts
firebase/node_modules/.bin/firebase emulators:exec --only firestore,auth --project demo-ftcteamhub 'node --test firebase/workspace.test.mjs firebase/edge-cases.test.mjs'
```

The emulator tests cover invitation and tenant isolation, two independently authenticated emulator sessions, message and task delivery, offline update, duplicate reports, per-user votes, stock history and revocation, plus the edge-case suite: atomic team creation and duplicate-code rejection, code-based joins, real Auth emulator Google sessions, many-member and multi-team setups, coordinator-only finance reads/writes, finance validation bounds, approver preservation, part plan/meeting roles and restore routing. Release verification still needs a configured build, real accounts and a live Firestore project.

On macOS, the simulator workflow seeds its own synthetic team and also tests two native Firebase iOS SDK sessions. It checks the SwiftData projection, chat delivery and restoration of the app's durable queue after reopening an offline workspace.

```bash
firebase/node_modules/.bin/firebase emulators:exec --only firestore,auth --project demo-ftcteamhub 'node firebase/seed-native.mjs && bash scripts/test-ios.sh'
```

## Deferred work

Shared video storage and access links, richer chat rooms and notification settings, and a dedicated debrief remain open. Account deletion, sole-administrator handoff, active-invite cancellation, local-cleanup retry, and Sign in with Apple now exist in the source tree but are not in the delivered `1.5 (10)` IPAs; they require a new signed build, the Apple capability and Firebase provider, deployed rules, and live-account testing, as described in [`docs/account-lifecycle.md`](../docs/account-lifecycle.md). Automatic provider linking for an email collision remains open. Finance, procurement/part plan and meetings now exist in 2.0 source but no 2.0 binary exists; finance reads/writes are coordinator-only in the new `financeRecords` collection, and legacy finance documents in `records` need a one-time coordinator migration. These modules still lack reimbursement/sponsor workflows, inventory reservations, multi-currency, PDF reporting and a delegated finance role. Full robot revisions, outreach, a document library, a rulebook knowledge base, and shared film upload remain unimplemented. Public-distribution account review and live field acceptance are still required. The team reference repository provided branding and base Firebase registration. Live Google sign-in still needs the matching OAuth client parameters from Firebase. Physical iPhone installation, authorized SMS testing and the real Wild Circuits scrimmage require the team's devices and staging access. The complete gap list is in [`docs/known-limitations.md`](../docs/known-limitations.md).
