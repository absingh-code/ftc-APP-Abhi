# Repository Lineage and Branch Inventory

## Three upstream repositories merged into one

| Repository | URL | Active window | Commits included | Latest included commit | Where it lives now |
|---|---|---|---|---|---|
| Prototype | `https://github.com/FTC-wildcircuits/FTC-2026-2027` | 2026-09-05 → 2026-10-05 | 137 reachable (122 main + 15 desktop branch) | `a2996fa` (2026-10-05) on `build-desktop-snapshot-20260927` | `archive/ftc-2026-2027/` |
| Prototype HIG branch | same repo | 2026-09-27 | 9 unique beyond main (131 reachable) | `06d072c` on `aabheer/ios-hig-command-center-revamp` | `archive/ftc-2026-2027-hig-revamp/` |
| Classic app | `https://github.com/absingh-code/app` | 2026-10-10 | 34 | `277ea1d` on `main` (redacted history; same tree as upstream `8cbc0a1`) | `archive/app-v1/` |
| Native app | `https://github.com/absingh-code/FTCTeamHub` | 2026-10-09 → 2026-12-16 | 49 existing + 1 new 2.0 source commit | `c1553ce` on `main` | repository root |

Unique upstream commits: **229** (122 + 15 + 9 + 34 + 49). With the 2.0 source commit and three subtree merge commits, `main` has 233 commits before the portfolio documentation commit.

## Branch inventory at merge time

### FTC-wildcircuits/FTC-2026-2027
- `main` / `Dev`: `4aa3c13` (2026-09-12), 122 commits.
- `aabheer/ios-hig-command-center-revamp` and `absingh-code-ftc-team-app-revamp`: `06d072c` (2026-09-27), 131 reachable commits (9 unique beyond main), not an ancestor of main.
- `build-desktop-snapshot-20260927`: `a2996fa` (2026-10-05), 137 reachable commits (15 unique beyond main); includes main ancestry. Used as the primary archived prototype because it is the newest state of that repo.
- Open PR #12 in upstream targeted `main`; its merge ref was not part of the default branch tip at merge time.

### absingh-code/app
- `main`: `277ea1d` (2026-10-10), 34 commits. This is the sanitized equivalent of upstream `8cbc0a1` (same tree).
- `security/firebase-auth-google-firestore`: `c517288` (merged into main through PR #1; sanitized equivalent of upstream `10eb8d1`). No unmerged branch work was present.

### absingh-code/FTCTeamHub
- All remote branch tips (`main`, `fix/*`, `upgrade/*`, `upgrade/teamhub-experience-ci`) were ancestors of `bc05ca7` at merge time. The 1.5 release commit is `bc05ca7`.
- Uncommitted 2.0 source work on `upgrade/teamhub-2-unified` was carried into the new root and committed as `c1553ce` on `main`; working tree state includes the App Store readiness fixes made for this merge.

## How the merge preserves history

1. The new repository starts from the native `FTCTeamHub` history at `bc05ca7`.
2. Commit `c1553ce` adds the 2.0 source, App Store readiness files and test suite.
3. Three subtree merges add the older trees under `archive/` while retaining each stream's commit graph:
   - `76c9a07` imports `archive/ftc-2026-2027/` from `a2996fa`.
   - `d14dbf5` imports `archive/ftc-2026-2027-hig-revamp/` from `06d072c`.
   - `e348e87` imports `archive/app-v1/` from the sanitized classic stream at `277ea1d`.
4. The portfolio documentation commit adds this narrative layer and the static site.

Use `git log --graph --oneline --all` to see the merged lines. Native and prototype commit IDs are unchanged. Classic app commits from upstream `6451ab9` onward have new IDs because that stream was rewritten to replace a leaked Gemini API key with `REDACTED_GEMINI_API_KEY`; the final tree matches upstream `8cbc0a1` exactly. Upstream `6451ab9` maps to `4da0966`, `eceb86f` maps to `05ed4dc`, and `8cbc0a1` maps to `277ea1d`.

## Mapping from old repositories to the new structure

| Old location | New location |
|---|---|
| `FTC-2026-2027/FTCTeamHub/...` | `archive/ftc-2026-2027/FTCTeamHub/...` (and HIG branch under `archive/ftc-2026-2027-hig-revamp/`) |
| `app/FTCTeamHub/...` | `archive/app-v1/FTCTeamHub/...` |
| `FTCTeamHub/App`, `Core`, `Features`, `Shared`, `Previews`, `Resources`, `Tests`, `UITests`, `firebase`, `scripts`, `docs`, `release`, `project.yml` | repository root (same paths, now on `main`) |

## Security and licensing notes

- The current root keeps `Resources/GoogleService-Info.plist` untracked (`.gitignore`) and provides `scripts/configure-firebase.py` for local or CI injection.
- The archived prototype and classic app snapshots include their original `GoogleService-Info.plist` files because those files were already public in the upstream repositories. They are Firebase client configuration, not server secrets. Restrict or rotate any keys if those old projects are reused.
- A historical embedded Gemini API key was found in upstream `absingh-code/app` commits `6451ab9`..`eceb86f`. It was removed from this repository's classic-app history during import. The key was already public upstream, so rotate or delete it in Google Cloud / AI Studio; the upstream repository history still contains it.
- No private signing keys, APNs keys, service-account JSON, `.p8`, `.p12`, provisioning profiles or `.env` secrets were found in the merged trees. `.p8` and signing material are scanned by `scripts/static-audit.py` self-test.
- No license file existed in any upstream repository. Choose and add a license before redistributing the source or archives.

## Repository identity (live)

- Canonical name: **`ftc-engineering-portfolio`**
- Live URL: `https://github.com/absingh-code/ftc-engineering-portfolio` (pushed 2026-12-16; one branch `main` and five tags)
- Default branch: `main`
- Description: "FTC Team Hub engineering portfolio: 3 merged repositories, timeline, screenshots, native SwiftUI app source and App Store readiness audit."
- Topics: `ftc`, `swiftui`, `ios`, `firebase`, `engineering-portfolio`, `robotics`.
- Verified live (2026-12-16): repository page, Privacy Policy, Support and Issues URLs return HTTP 200.
