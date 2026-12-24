# Release Engineering

## Toolchain

| Requirement | Version used |
|---|---|
| macOS | Xcode 26.6 build host (`BuildMachineOSBuild 25G332`) and Xcode 27.1 host (`26A434`) |
| Xcode | 26.6 (`DTXcode 2660`, `17F113`) and 27.1 (`DTXcode 2710`, `27A9275`) |
| iOS SDK | `iphoneos26.5` / `iphoneos27.1` |
| XcodeGen | Installed by CI if absent (`brew install xcodegen`) |
| Python | 3.10+ for `configure-firebase.py`, `verify-ipa.py`, `static-audit.py` |
| Node | 22 for Firebase emulator tests |
| Java | 21 for the Firestore emulator |
| pnpm | 11.25.0 for the Firebase test workspace |

`project.yml` pins Firebase 12.6.0, GoogleSignIn 9.0.0, MLX 0.31.6, and MLXLM 2.31.3. The 2.0 source declares version 2.0, build 16. It also adds `Resources/PrivacyInfo.xcprivacy` and sets `ITSAppUsesNonExemptEncryption = false` in `Resources/Info.plist`. CI run `50586177643` (commit `bac18cc`) builds the unsigned 2.0 (11) archive and two IPAs as GitHub Actions artifacts; the files in `release/` are still the 1.5 (10) archives.

Before any App Store submission, run the App Review guideline cross-check and Mac checklist in [`app-store/README.md`](app-store/README.md). The readiness verdict is **not ready to submit yet**: compile, simulator tests, live backend smoke tests, static audit, unsigned IPAs, the paid Apple Developer membership with the App ID, Services ID and Sign in with Apple key, the App Store Connect Admin Team API key, the four Apple GitHub secrets, three 10-screen App Store screenshot sets (30 PNGs) and the signed uploads of 2.0 (13), (14) and (15) to App Store Connect (runs `51501641803`, `51517258062`, `51524324170`) are in place, but the Firebase Apple provider, TestFlight device tests, live interactive Google/Apple/email tests, the App Store Connect listing entries and the seeded review demo accounts are still required (exact answers and steps: [`app-store/app-store-connect-listing.md`](app-store/app-store-connect-listing.md)). Privacy/support text is in [`app-store/privacy-policy.md`](app-store/privacy-policy.md), [`app-store/support.md`](app-store/support.md), [`app-store/app-store-listing.md`](app-store/app-store-listing.md) and [`app-store/review-notes.md`](app-store/review-notes.md).

## Configuration

The app includes a working iOS Firebase configuration for `com.wildcircuits36611.teamhub` in `Resources/GoogleService-Info.plist`, with the matching Google callback in `Resources/Info.plist`.

- Local: no setup needed; the tracked live client config is used.
- CI: optional override through the repository secret `FTCTEAMHUB_FIREBASE_PLIST_BASE64`.
- Optional phone auth: `FTCTEAMHUB_FIREBASE_PHONE_CALLBACK_SCHEME` set to the Firebase iOS app's Encoded App ID.
- Sign in with Apple (carried by the signed 2.0 (13) build; the App ID capability, Services ID and Sign in with Apple key are created, but it is not live-tested): enable the Apple provider in Firebase Authentication with the Services ID and OAuth code flow (needed for token revocation). The **App Store signed release** workflow uses the App Store Connect Team API key for cloud signing and regenerates the distribution profile. `scripts/Device.entitlements` and `scripts/Simulator.entitlements` carry `com.apple.developer.applesignin`. The unsigned IPA cannot embed the entitlement, so Apple sign-in cannot complete there; when Apple returns the capability failure, the app shows an unavailable-build error. Use a signed build with the capability. See [`account-lifecycle.md`](account-lifecycle.md).

`scripts/configure-firebase.py` validates the plist's bundle ID and Google client fields and refreshes the reversed client ID URL scheme in the built `Info.plist`. The live client plist is tracked; build scripts restore both files after a build.

Deploy the Firestore rules and index configuration before testing (already deployed on `wild-circuits-team-hub`):

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

The chat query orders only by `createdAt`, which uses Firestore's automatic single-field index; `firestore.indexes.json` has no composite indexes and only disables indexing on `records.data`. The emulator does not enforce index configuration, so verify chat on staging after any fresh deployment.

The rules now accept verified `apple.com` accounts and authorize administrator handoff, role-normalized self-departure (`active: false` plus `role: member`), membership-index deletion after deactivation, administrator invite listing, coordinator invite deletion, and personal watchlist cleanup. Deploy the rules before testing Sign in with Apple or account deletion; the administrator invite-list query fails against the old rules. The rule change does not alter the delivered IPAs.

Version 2.0 also adds the `budget`, `financeEntry`, `purchase`, `bomLine` and `meeting` record kinds, with finance kinds stored in the coordinator-only `financeRecords` collection. **Deploy the rules before testing Operations against a live project**: without them, these records are rejected even though the app can render locally. The emulator suite covers coordinator-only finance reads/writes, any-team workspace creation, code-based invites and the new roles, and the same rules are deployed to the live `wild-circuits-team-hub` project (verified 2026-12-17 by API smoke tests). Any pre-2.0 finance documents left in `records` need a one-time coordinator migration as described in [`operations.md`](operations.md).

## Local build and test

```bash
python3 scripts/configure-firebase.py
xcodegen generate
bash scripts/test-ios.sh
bash scripts/build-unsigned-ipa.sh
```

Outputs:

- Archive: `build/release/FTCTeamHub.xcarchive`
- IPA: `build/release/FTCTeamHub-<version>-<build>-unsigned.ipa`
- Digest: `build/release/sha256.txt`
- Commit: `build/release/commit.txt`
- Build log: `build/release/xcodebuild.log`

`test-ios.sh` picks the newest available iPhone runtime, or `FTCTEAMHUB_SIMULATOR_RUNTIME` (for example `iOS-26-2`), runs unit and UI tests, and exports screenshot attachments to `build/test/screenshots`. The per-test execution allowance is 420 seconds so the 10-screen App Store screenshot capture test can finish on slow CI runners.

## Verify the 2.0 source tree without Xcode

On Windows (or any host without Xcode) the source and Firebase rules can still be checked:

```bash
python3 scripts/swift-sanity.py
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py
PATH="../.tools/node/node-v22.14.0-win-x64:$PATH" \
  node firebase/node_modules/firebase-tools/lib/bin/firebase.js emulators:exec \
  --only firestore,auth --project demo-ftcteamhub \
  "node --test firebase/workspace.test.mjs firebase/edge-cases.test.mjs"
```

Expected: `swift-sanity` passes, the static audit passes against `release/app-source-manifest.2.0.txt`, the self-test catches its forbidden fixtures, and the emulator reports 176/176. These checks do **not** compile SwiftUI, render a screen, or install an app. A green run is source evidence only.

After changing app-target sources, regenerate the manifest deliberately:

```bash
python3 scripts/static-audit.py --write-manifest
```

The default manifest is now `release/app-source-manifest.2.0.txt`. `release/app-source-manifest.txt` remains the integrity record for the delivered 1.5 IPAs; do not overwrite it.

## Signed build

See [`signed-build.md`](signed-build.md) for the verified bundle ID/capability table, Firebase plist steps, paid-program and provisioning requirements, the Xcode GUI archive/export flow, and Windows limitations.

Only on an authorized Mac with a valid codesigning identity, a provisioning profile for `com.wildcircuits36611.teamhub`, and a team-approved `ExportOptions.plist`:

```bash
cp scripts/ExportOptions.release-testing.plist.example scripts/ExportOptions.plist
# Replace ABCDE12345 in scripts/ExportOptions.plist with the real 10-character team ID.
export FTCTEAMHUB_APPLE_TEAM_ID=ABCDE12345
export FTCTEAMHUB_EXPORT_OPTIONS_PLIST="$PWD/scripts/ExportOptions.plist"
bash scripts/build-signed-ipa.sh
```

The script:

1. Rejects a malformed team ID, a non-absolute/missing export plist, a mismatched `teamID`, a non-`export` destination, and an empty keychain.
2. Refuses to start with any dirty worktree (including untracked files) and a modified `Resources/Info.plist`, so the recorded commit identifies the source; it restores the plist after the build.
3. Configures Firebase, generates the project, archives with `DEVELOPMENT_TEAM`, `-skipPackagePluginValidation`, and provisioning updates, exports, and requires exactly one IPA.
4. Verifies the ZIP, deep/strict signature, `TeamIdentifier`, bundle ID, embedded Firebase plist, and Sign in with Apple entitlement, then writes SHA-256 and commit files.

Signing does not change the app source. Keep the bundle ID: the embedded Firebase iOS app and reversed Google client scheme are bound to it. A different bundle ID needs a matching Firebase app, plist, and OAuth client.

## CI

`.github/workflows/ios.yml` runs on pushes to `main` and `upgrade/**`, pull requests to `main`, and manual dispatch.

| Job | Runner | What it proves |
|---|---|---|
| `ipa` | `macos-26` | Release archive and unsigned IPA on Xcode 26 |
| `simulator` | `macos-26` | Firebase emulators, seeded native workspace, unit + UI tests, screenshot export |
| `film-ipa` | `xcode-27` | Release archive with the iOS 27 film-vision path |
| `firebase` | `ubuntu-latest` | Firestore rules and two-client collaboration tests |

The `film-ipa` job requires a runner labeled `xcode-27`. Confirm the repository's runner group before depending on it.

Two manual workflows support App Store publishing:

| Workflow | Trigger | What it does |
|---|---|---|
| `.github/workflows/app-store.yml` | Manual dispatch | Archives unsigned, ad-hoc signs the device entitlements, then cloud-signs an App Store IPA at export with an App Store Connect Team API key (Admin role); verifies the signature, Apple Distribution authority, nested framework signatures, Sign in with Apple entitlement, embedded profile, privacy manifest and Firebase config with `codesign` and `verify-ipa.py --signed`, and optionally uploads to App Store Connect / TestFlight. Needs four repository secrets; see [`app-store/submission-runbook.md`](app-store/submission-runbook.md). |
| `.github/workflows/app-store-screenshots.yml` | Manual dispatch | Runs `UITests/AppStoreScreenshotTests.swift` on a 6.9-inch iPhone simulator, a 6.3-inch Dynamic Island iPhone simulator and a 13-inch iPad simulator, validates accepted App Store pixel sizes and uploads the screenshot sets and test logs. |

Neither workflow replaces a signed TestFlight device test. The signed workflow ran three times on 2026-12-24: run `51493182234` (run 1, commit `637609b`) lost attempt 1 to the macOS runner queue and failed attempt 2 in `xcodebuild archive` because automatic signing requested a development profile; commit `f279b68` switched to an unsigned archive, ad-hoc signing with the device entitlements and cloud signing at export; run `51498210424` (run 2, build 12) archived and exported a valid signed IPA but stopped at the `codesign -dv` authority check on macOS 26.6; commit `7323020` uses `codesign -dvv`; and run `51501641803` (run 3, build 13, commit `7323020`) passed every step and **uploaded the signed 2.0 (13) IPA to App Store Connect** (artifact `FTCTeamHub-app-store-3`; SHA-256 `6ee88559fca23c6f22a91daee6d225f0b842c22e410e9f698107b26921599349`). All four Apple repository secrets are set (verified 2026-12-24). The screenshot workflow run [`51435711687`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51435711687) on commit `c3f9b09` captured ten screens per set and produced the 30 committed PNGs in `docs/app-store/screenshots/` (iPhone 17 Pro Max, iPhone 17 Pro, iPad Pro 13-inch (M5); iOS 26.5, Xcode 26.6), including the sign-in legal footer and Settings About credit.

Run [47477616515](https://github.com/absingh-code/FTCTeamHub/actions/runs/47477616515) is the provenance for the delivered IPAs. Its Xcode 26 artifact digest is `sha256:6c323fb7…badf1f`; the Xcode 27 artifact digest is `sha256:9b26b7ca…ea1a9a8`. Both were recomputed locally.

## Install an unsigned IPA

An unsigned IPA is an archive, not an installable app. Sign it with a development or Ad Hoc identity and a profile that includes the target device UDID. Xcode's Devices window, Apple Configurator, or a reputable sideloading tool can do this. The signing identity need not be the team's distribution identity for a local test.

Before installing:

- Use a Firebase iOS app registered for the exact bundle ID, or update the plist/OAuth client and rebuild.
- If the device is not in the profile, add it and regenerate the profile.
- Expect Google sign-in to fail if the URL scheme or bundle ID no longer matches Firebase.

The delivered archives are unsigned, so their `embedded.mobileprovision` is intentionally absent and `codesign --verify` will fail until they are signed. That is expected, not a packaging defect.

## Verify the delivered package

No Mac is needed:

```bash
(cd release && sha256sum -c SHA256SUMS.txt)
python3 scripts/verify-ipa.py release/*.ipa
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py
```

`verify-ipa.py` checks the ZIP, bundle, plist, Mach-O platform/CPU/min-OS, unsigned state, Firebase configuration, Google URL scheme, asset catalog, and published SHA-256. `static-audit.py` re-hashes every app-target file against a manifest, checks git HEAD, and rejects cloud-AI providers, private keys, signing files, and unapproved `.env` files. Its `--self-test` proves the forbidden-file scan rejects a temporary `.p8`/`.env` fixture.

`release/app-source-manifest.txt` describes the source used for the delivered `1.5 (10)` IPAs. The 2.0 app target is recorded separately in `release/app-source-manifest.2.0.txt` (90 files) and checked by the default audit. CI run `50932046680` (commit `19e5d12`) builds two unsigned 2.0 (11) IPAs as workflow artifacts and passes 38 unit-bundle tests (21 general + 2 native integration + 15 direct onboarding), 13 UI smoke tests and 176/176 emulator tests; `release/` still contains only the 1.5 (10) archives. The default audit no longer reports 2.0 source drift; it only warns while packaging or documentation changes are uncommitted. Regenerate `release/app-source-manifest.2.0.txt` with `--write-manifest` after any app-target change and verify the new run before recording a new commit. Never regenerate the manifest to hide an unintended change: it is a drift detector, not proof that a binary came from the current tree.

## Reproduce the exact source

```bash
git clone https://github.com/absingh-code/FTCTeamHub.git
cd FTCTeamHub
git checkout bc05ca7945c72a7d5e149bec4caf4617fb324b05
python3 scripts/configure-firebase.py   # needs the authorized plist
xcodegen generate
bash scripts/build-unsigned-ipa.sh
```

A rebuild is byte-for-byte reproducible only with the same Xcode build, SDK, dependency resolution, and Firebase plist. The delivered SHA-256 values identify the exact archives from CI; a local rebuild may differ in timestamps or signing metadata even when behavior is identical.

## Release checklist

- [ ] `git status` clean; commit equals `bc05ca7` or a reviewed successor.
- [ ] App-source manifest matches (`scripts/static-audit.py`).
- [ ] `xcodegen generate` succeeds.
- [ ] Unit and UI tests pass on the chosen simulator runtime.
- [ ] Firebase emulator suite passes.
- [x] Firestore rules are deployed to `wild-circuits-team-hub`; a live chat message post and `orderBy(createdAt desc)` query succeeded on 2026-12-17 (no composite index needed).
- [ ] Archive succeeds for both Xcode 26 and 27 if the film path matters.
- [ ] `verify-ipa.py` passes on every artifact.
- [ ] SHA-256 and commit recorded next to each IPA.
- [x] Sign in with Apple capability enabled on the App ID `com.wildcircuits36611.teamhub` (created 2026-12-24).
- [x] `codesign -d --entitlements :-` shows `com.apple.developer.applesignin` on the signed build (build 2.0 (13), run `51501641803`: `ipa-entitlements.plist` has `applesignin`, `beta-reports-active`, `get-task-allow=false`).
- [ ] Firebase Apple provider configured (Email/Password and Google are enabled; Firestore rules are deployed).
- [x] Signed export verified with `codesign --verify --deep --strict` (run `51501641803`: `codesign -dvv` shows Apple Distribution → WWDR → Apple Root CA, Team ID `63A8R325TS`; `verify-ipa.py --signed` PASS).
- [x] Signed build uploaded to App Store Connect (build 2.0 (13), run `51501641803`, 2026-12-24; artifact `FTCTeamHub-app-store-3`).
- [ ] App Store Connect record name/platform confirmed and build 2.0 (13) processed in TestFlight (four Apple secrets set and verified 2026-12-24).
- [ ] App Store screenshots uploaded for the 6.3-inch iPhone medium (required) and 13-inch iPad (required) sets; the 6.9-inch iPhone set is optional (30 PNGs ready in `docs/app-store/screenshots/`).
- [ ] Physical-device smoke test: launch, sign in, event load, scout save, chat, camera, offline/reconnect.
- [ ] Live-account test with two users and a revoked member.
- [ ] Account lifecycle matrix passed: Apple sign-in (shared and relay email), password/Google/Apple reauthentication, stale-session refusal, sole-administrator handoff, sole-member warning with active-invite cancellation, invite/deletion race observation, forced local-cleanup retry, unverified-account deletion, and two-account isolation.
- [ ] Confirm Apple token revocation succeeds from the signed build, and that the manual-removal notice appears when it cannot complete.
- [ ] Known limitations reviewed with the team.
