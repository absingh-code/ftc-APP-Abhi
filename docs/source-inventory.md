# Source Inventory and Repository Forensics

## 1. Repositories

Both supplied repositories were cloned and all remote branches were fetched.

### `absingh-code/FTCTeamHub`

| Branch | Tip | Note |
|---|---|---|
| `main` | `c9c98b1` | Older default branch; superseded by the experience upgrade |
| `upgrade/teamhub-experience-ci` | **`bc05ca7`** | **Chosen base.** CI-built and tested, full feature stack, both IPAs |
| `upgrade/competition-workspace` | `9aa2fce` | PR #1 baseline; earlier competition slice |
| `upgrade/shared-team-workspace` | `84a2094` | Earlier tenant workspace |
| `upgrade/match-day-release` | `622cf4c` | Earlier match-day slice |
| `upgrade/native-collaboration-ci-check` | `bff3be9` | Collaboration CI check |
| `fix/native-collaboration-ci` | `bff3be9` | Same commit as the CI check |
| `fix/teamhub-experience-upgrade` | `96081b8` | Intermediate fix |
| `fix/wildcircuits-bundle-id` | `4f237a2` | Bundle-ID fix |
| `upgrade/wildcircuits-bundle-id-check` | `4f237a2` | Same commit as the fix |
| `upgrade/emulator-connectivity-retry` | `b19a45a` | Emulator retry |

### `absingh-code/app`

| Branch | Tip | Note |
|---|---|---|
| `main` | `8cbc0a1` | Legacy app; 60 tracked files, 46 Swift files, 9,518 lines |
| `security/firebase-auth-google-firestore` | `10eb8d1` | Security work on the legacy app |

> These are upstream tip SHAs recorded at inspection time. In the portfolio repository, the classic-app stream is archived with a redacted history: upstream `main` `8cbc0a1` maps to `277ea1d` and upstream security branch tip `10eb8d1` maps to `c517288` (same final tree). An embedded Gemini API key from upstream commits `6451ab9`..`eceb86f` was replaced with `REDACTED_GEMINI_API_KEY` during import. On 2026-12-16 the upstream repository branches were also force-pushed to those sanitized IDs (`277ea1d` and `c517288`); GitHub PR #1's head ref still points to the old upstream commit. The key was verified invalid on 2026-12-17 (HTTP 401 from the Gemini API). See `archive/README.md`.

## 2. Why `bc05ca7`

- It is the only branch with the complete feature stack: competition workspace, scouting, native collaboration, practice, film, local assistant, scrimmages, moderation, portability, and search.
- It contains the bundle-ID fix, collaboration CI fix, emulator retry, and shared-workspace work; the other branches are ancestors or side checks.
- Its CI run [47477616515](https://github.com/absingh-code/FTCTeamHub/actions/runs/47477616515) is green in all four jobs, including both unsigned IPAs and the simulator suite.
- It is substantially larger and more complete than `app/main`: 60 Swift files and 12,051 lines versus 46 files and 9,518 lines, with a tested Firestore ruleset and native collaboration suite.
- It preserves the features the brief requires (Google sign-in, chat, tasks, notebook, ideas, inventory, scouting, favorites, settings, deep links) while using the native design system.

## 3. Local branch

A local branch `upgrade/teamhub-2-unified` was created from `bc05ca7`. No remote branch was pushed, no force-push was used, and no remote history was rewritten. Compiled app source was not modified after the verified build. The post-build changes are documentation, release artifacts, verification scripts, a `README.md` update, and one deploy-only Firestore chat index.

`release/app-source-manifest.txt` hashes the 68 app-target files used for the delivered build (Swift, resources, project.yml, rules, indexes). The post-release auth source is recorded separately in `release/app-source-manifest.auth-work.txt` with 70 files, including the new Apple/deletion views. `scripts/static-audit.py` recomputes the selected manifest and checks git HEAD.

## 4. Legacy feature inventory

The older `app` repository contains:

- SwiftData models: `Models`, `PitOpsModels`, `ScoringModels`, `ScoutingReport`, `TeamCalendarEvent`, `TeamSettingsModels`, `TrackedTeam`.
- Services: `AuthenticationManager`, `ChatService`, `CloudWipeService`, `FTCScoutAPIClient`, `FirebaseSyncService` (+ season hook), `GeminiService`, `KeychainService`, `NotificationScheduler`, `SeasonEventSync`.
- Views: Assistant, Chat, Dashboard, Global Search, Ideas, Live Data, Login, Match Timer, Module Hub, Notebook, Pit Ops, QR Scanner, Roster, Rulebook Q&A, Scoring Simulator, Scouting, Season Schedule, Tasks, Team Dashboard, Team, Testing.
- Reset machinery: `DataResetManager`, `SecretResetTrigger`, cloud wipe.

## 5. Disposition

| Legacy capability | This release | Reason |
|---|---|---|
| Google sign-in | Preserved via Firebase + GoogleSignIn | Required |
| Email sign-in/verification | Added | Required |
| Chat | Preserved and rebuilt with durable outbox and pagination | Required |
| Tasks | Preserved, shared and revision-checked | Required |
| Notebook | Preserved, shared, templates/search | Required |
| Ideas and votes | Preserved, one vote per member | Required |
| Inventory and QR | Preserved, atomic stock history, QR labels | Required |
| Scouting and pit reports | Rebuilt with versioned schema, drafts, coverage | Required |
| Favorites/watchlist | Preserved, per-account Firestore sync | Required |
| Team calendar | Preserved | Required |
| Settings | Rebuilt (appearance, assistant, sync, legacy export) | Required |
| Deep links | Preserved (auth callback, app links) | Required |
| Match timer | Not carried | Out of scope for this release; documented |
| Scoring simulator | Not carried | Out of scope; documented |
| Sponsors and expenses | Not carried | Finance deferred; documented |
| Live data tab | Not carried | Provider refresh is in Events; documented |
| `InsightsEngine` | Not carried | No tested insight model; documented |
| Rulebook Q&A | Not carried | Gemini removed; no grounded rulebook library yet |
| Gemini assistant | Removed | Brief requires on-device-only AI |
| Destructive reset/cloud wipe | Removed | Unsafe in a shared workspace; no shipping reset path |
| Notifications/APNs | Partial | Scheduler scaffolding exists; push capability not registered |
| Account deletion / Sign in with Apple | Source-ready after the 1.5 build | Not in the delivered IPAs; needs a signed rebuild, Firebase Apple provider and OAuth code-flow configuration, deployed rules, and live testing including Apple revocation |

## 6. What was preserved from the native branch

The chosen branch already contains:

- Five-tab shell and Hub directory.
- Competition workspace with FTCScout REST/GraphQL, caching, event packet, brief, match detail, calendar, team profile, shortlist.
- Scouting forms, assignments, coverage, drafts, CSV.
- Shared workspace with tasks, notes, ideas, inventory, chat, announcements, votes, moderation, roster, invites.
- Practice lab, issues, checklists, battery, scrimmages.
- Film library and on-device assistant (Apple FM + MLX).
- Season handoff, workspace export, restore rehearsal.
- Firebase rules, indexes, emulator seed/tests.
- CI, unsigned/signed build scripts, simulator tests, screenshots.

This release did not reimplement those features. It verified them, documented them, and packaged the real build.

## 7. Code and test size

| Metric | Value |
|---|---|
| Tracked files | 86 |
| Swift files | 60 |
| Swift lines | 12,051 |
| Firestore rules | 328 lines |
| Firebase collaboration tests | 386 lines, 9 tests |
| Unit tests | 15 functions (14 app + 1 native collaboration) |
| UI smoke tests | 10 |
| Screenshots | 17 |

## 8. CI provenance

Run `47477616515`:

- `ipa` — `macos-26`, Xcode 26.6, archive + unsigned IPA.
- `simulator` — `macos-26`, Firebase emulators, seeded fixtures, 14 app unit + 1 native integration + 10 UI tests, screenshot export.
- `film-ipa` — `xcode-27`, Xcode 27.1, archive + vision IPA.
- `firebase` — `ubuntu-latest`, rules and two-client collaboration tests.

Artifact ZIP digests match GitHub's reported digests. IPA digests match the build's `sha256.txt`.

## 9. Release artifacts

`release/` contains:

- `FTCTeamHub-1.5-10-xcode27-unsigned.ipa` (primary).
- `FTCTeamHub-1.5-10-xcode26-unsigned.ipa` (compatibility).
- `SHA256SUMS.txt`.
- `commit.txt`.
- `app-source-manifest.txt`.
- `ci/` build/test logs and the simulator screenshot manifest.
- `verification/ipa-verification.txt`, `firebase-emulator.log`, `static-audit.txt`.

## 10. Non-goals

- No merge of the legacy Firebase project.
- No automatic data migration.
- No new binary after the verified commit.
- No signed distribution.
- No claim that an unexecuted acceptance test passed.
