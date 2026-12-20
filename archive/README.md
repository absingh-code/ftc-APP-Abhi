# Archived Repositories

This folder preserves the two earlier GitHub repositories that led to the current native Team Hub 2.0 app. Their histories were merged into `main` with subtree merges. Native and prototype commit IDs are unchanged. The classic app stream was rewritten only to remove an embedded API key; its sanitized history is fully reachable here.

| Archive path | Upstream repository | Snapshot included | History |
|---|---|---|---|
| `ftc-2026-2027/` | `https://github.com/FTC-wildcircuits/FTC-2026-2027` | `build-desktop-snapshot-20260927` at `a2996fa` (2026-10-05) | 137 reachable commits (122 on `main` through `4aa3c13`, plus 15 desktop-snapshot commits) |
| `ftc-2026-2027-hig-revamp/` | same repository | `aabheer/ios-hig-command-center-revamp` at `06d072c` (2026-09-27) | 9 commits beyond `main`, 131 reachable commits total (also mirrored by `absingh-code-ftc-team-app-revamp`) |
| `app-v1/` | `https://github.com/absingh-code/app` | `main` at `277ea1d` (2026-10-10); same tree as original upstream `8cbc0a1`; upstream now also at `277ea1d` | 34 commits, including merged PR #1 from `security/firebase-auth-google-firestore`; history rewritten to redact an embedded Gemini API key |

## Snapshot notes

### `archive/ftc-2026-2027/`

The earliest prototype of Team Hub (September 5 – October 5, 2026). It started as a single SwiftUI test app with SwiftData models, scouting, tasks, engineering notebook, ideas, messaging, Firebase sync and an unsigned IPA GitHub Actions workflow. The `build-desktop-snapshot-20260927` branch holds later HIG refresh, Xcode 26 build fixes, iPad orientation support, sideloading documentation and the App Intents metadata fix. The upstream default `main` branch (`4aa3c13`) is an ancestor of this snapshot. `Dev` has the same tip as `main`.

This archive includes the original `FTCTeamHub/GoogleService-Info.plist` from the public upstream repository. That file contains Firebase client identifiers (API key, app ID, client ID) that Firebase treats as client configuration, not server secrets. The current app root tracks its own live public Firebase client plist and can override it from a CI secret. If you reuse that old Firebase project, restrict the old API key and review its OAuth clients.

### `archive/ftc-2026-2027-hig-revamp/`

A parallel September 27, 2026 visual/experience refresh branch (`aabheer/ios-hig-command-center-revamp`, also pushed as `absingh-code-ftc-team-app-revamp`). It contains sign-in/dark-mode polish, season experience, readiness checklists, cloud sync preference/backfill and sideload release work. It is not an ancestor of the desktop snapshot, so it is preserved as a separate reference snapshot. The production app line did not merge this branch directly; the native revamp rewrote the app instead.

### `archive/app-v1/`

The October 10, 2026 classic SwiftUI continuation. It adds Firebase Authentication and Google Sign-In UI, membership-gated Firestore rules, a Gemini rulebook assistant whose API key moved from source code to the device Keychain, a fresh local store, season events Firestore sync, and a one-time cloud/local wipe service. It ends at sanitized commit `277ea1d` (same file tree as upstream `8cbc0a1`, "Skip users/teamMembers in cloud wipe").

**Secret redaction and key action:** upstream commit `6451ab9` added a hard-coded Gemini API key in `FTCTeamHub/Services/GeminiService.swift`; the key stayed in history through `eceb86f` (sanitized `05ed4dc`). GitHub push protection blocked the portfolio push because of it. The archived history in this repository replaces that key with `REDACTED_GEMINI_API_KEY` in every affected commit, so commits from `6451ab9` onward have new IDs; the final tree is byte-for-byte identical to original upstream `8cbc0a1`. **On 2026-12-16 the upstream `absingh-code/app` branches were also rewritten and force-pushed to the same sanitized history: `main` is now `277ea1d` and `security/firebase-auth-google-firestore` is `c517288`.** GitHub PR #1's read-only head ref and existing older clones can still contain the old commit history. **On 2026-12-17 the key was verified invalid:** it belonged to project `gen-lang-client-0061673450` ("Gemini Project 3"), that project no longer has the key, and the live Gemini API rejects the key with HTTP 401. GitHub secret-scanning alert #1 is resolved as `revoked`.

The classic app included a cloud Gemini assistant. The current native app **does not** ship that provider: 2.0 uses only an optional on-device assistant, as documented in `docs/assistant.md`. These archived files are kept for history and are not compiled by the root project.

### Upstream cleanup verification (2026-12-16)

- `absingh-code/app` branches were rewritten and force-pushed: `main` `8cbc0a1` → `277ea1d`; `security/firebase-auth-google-firestore` `10eb8d1` → `c517288`.
- Final tree hashes match the original tips: `main` `b40f0fbc4764c0707783760a68188013fd83a3b6`, security branch `7b2558fab66c31acb75d8d3f4dcca700f74f36e8`.
- A fresh clone has 34 commits on `main`, no `AQ.*` API-key strings in reachable history, and the old `8cbc0a1` object is absent.
- The local workspace clone `app/` was updated to `277ea1d` and pruned; temporary rewrite backups were removed.
- Residual: merged PR #1's read-only `refs/pull/1/head` still points to old `10eb8d1`; older clones and GitHub cached views can retain old commits until GitHub Support purges them. GitHub secret scanning and push protection are enabled. Alert #1 (leaked Gemini key) is resolved as `revoked` on 2026-12-17. Alert #2 (open) is the Firebase iOS client key from the archived `GoogleService-Info.plist`; it matches the active `iOS key (auto created by Firebase)` in `ftcteamhub-24211`, restricted to Firebase APIs with no iOS bundle restriction.

### Google Cloud verification (2026-12-17)

Checked via the Cloud CLI and Cloud Monitoring API:

- The leaked key belonged to project `gen-lang-client-0061673450` ("Gemini Project 3", created 2026-10-10). The project has no active or soft-deleted API keys. A request to `generativelanguage.googleapis.com` with the leaked key returns HTTP 401 "API key not valid"; a control request with an active key returns HTTP 200. No deletion was needed.
- Cloud Monitoring records **zero** `generativelanguage.googleapis.com` requests for that project from 2026-10-10 to 2026-12-17.
- Excluding one test call made during this check, Cloud Monitoring records 117 requests and 11,704 output tokens from 2026-10-10 through 2026-12-06 across the other five Gemini projects: 96 requests on Oct 10, 12 on Oct 11, 6 on Nov 17 and 3 on Dec 6. They are spread across `gen-lang-client-0568642863`, `gen-lang-client-0088216388`, `gen-lang-client-0546743329` and `gen-lang-client-0247670933`; `gen-lang-client-0539113209` had none. The AI Studio usage page itself was not opened; these figures come from Cloud Monitoring.
- No project on the account has billing enabled. The only billing account, `01AEB6-7424C2-763C22` ("My Billing Account"), is closed. Attempts to create a budget or a Gemini API spend cap on 2026-12-17 were rejected with HTTP 400. No paid usage or charges can accrue while billing stays disabled. Past invoices and cost reports were not retrieved; the Cloud Billing API exposes account and billing-link state, not cost history, and the billing console needs an interactive sign-in. To get a monthly Gemini API spend cap, reopen a billing account and create the cap in Cloud Billing or AI Studio.

## How to inspect the history

```bash
# Show the archive merge commits on the main line
git log --oneline --first-parent -- archive

# Show the original history preserved in an archive snapshot
git log --oneline archive/ftc-2026-2027 -- FTCTeamHub
git log --oneline archive/app-v1

# See every commit in a table
open portfolio/commit-history.md
```

## Scope and licensing

- The archive folders are read-only reference snapshots. Do not build from them; use the repository root for the 2.0 app.
- None of the three upstream repositories contained a license file at merge time. No open-source license is granted by this portfolio merge. Add a license before redistributing the source or archived code.
- Prototype archive histories were imported unmodified. The classic app history was rewritten only to redact the leaked API key described above. Historical code may contain superseded names, old Gemini references, old credentials-handling notes and earlier bundle IDs. Treat those as history, not current guidance.
