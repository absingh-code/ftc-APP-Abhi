# Release Package — 1.5 (10)

Do not edit or re-zip the IPAs. Their SHA-256 values identify the exact archives produced by CI.

## Contents

| Path | What it is |
|---|---|
| `FTCTeamHub-1.5-10-xcode27-unsigned.ipa` | Primary unsigned arm64 build, Xcode 27.1, iOS SDK 27.1, includes iOS 27 film review |
| `FTCTeamHub-1.5-10-xcode26-unsigned.ipa` | Compatibility unsigned arm64 build, Xcode 26.6, iOS SDK 26.5 |
| `SHA256SUMS.txt` | Digests for both IPAs |
| `commit.txt` | Source commit recorded by the build |
| `app-source-manifest.txt` | SHA-256 of the app-target files used for the delivered `1.5 (10)` IPAs |
| `app-source-manifest.2.0.txt` | SHA-256 of the unbuilt 2.0 (11) source tree; not a release artifact and not comparable to the 1.5 IPAs |
| `app-source-manifest.auth-work.txt` | SHA-256 of the post-release source tree that adds Sign in with Apple and account deletion; this source has not been built |
| `ci/` | Build/test logs and the simulator screenshot manifest |
| `verification/ipa-verification.txt` | Full binary verification output |
| `verification/checksum-verification.txt` | `sha256sum -c` output for both IPAs |
| `verification/audit-self-test.txt` | Forbidden-file scan negative-test output |
| `verification/firebase-emulator.log` | Locally rerun rules/collaboration suite for the delivered build |
| `verification/firebase-emulator-auth-work.log` | Rerun after the auth/deletion rules change; 12/12 tests pass |
| `verification/static-audit.txt` | Release-source manifest and AI/secret audit output |
| `verification/static-audit-2.0.txt` | 2.0 source manifest and audit output; source evidence only |
| `verification/swift-sanity-2.0.txt` | Structural Swift checks for the unbuilt 2.0 source |

The 2.0 source is **not** in these IPAs. It adds Operations, the Console UI, and a rules change; build it separately and keep these archives unchanged. `release/app-source-manifest.2.0.txt` is provenance for the unbuilt tree, not a substitute for an archive.

## Digests

```
c85ad3edc903404036c5d729f0e0ba09ab9aba915e6382345fa98aa39f7ee6f5  FTCTeamHub-1.5-10-xcode27-unsigned.ipa
98d351fc892459e55734e1f2c2b7ee2288bb3910b6eb22cc3805d29cd31e2aa0  FTCTeamHub-1.5-10-xcode26-unsigned.ipa
```

## Provenance

- Repository: `https://github.com/absingh-code/FTCTeamHub`
- Branch: `upgrade/teamhub-experience-ci`
- Commit: `bc05ca7945c72a7d5e149bec4caf4617fb324b05`
- CI: [run 47477616515](https://github.com/absingh-code/FTCTeamHub/actions/runs/47477616515)
- Xcode 26 artifact ZIP SHA-256: `6c323fb731260d5b4776403edb31fea09ad7413e2ae868ce774bb834ddbadf1f`
- Xcode 27 artifact ZIP SHA-256: `9b26b7ca7f7f66a71995365224ae8a249eb4cc78e5ca3b7227314ca99ea1a9a8`

The artifact ZIP digests were recomputed locally and match GitHub's reported digests. The IPA digests match the build's `sha256.txt`.

The one post-build server change configures the Firestore composite index for the chat query. Firestore requires it for the two-field order; deploy it with `firebase deploy --only firestore:indexes` and verify chat on staging. The emulator does not enforce composite indexes, and this environment did not have a live project to prove the deployed index.

## Source status after this package

These IPAs remain the `1.5 (10)` archives from `bc05ca7`. The working tree now also contains Sign in with Apple, provider-aware reauthentication, in-app account deletion, a sole-administrator handoff, active-invite cancellation for unaided teams, and a local-cleanup retry journal. **None of that is in these IPAs.** It needs a new signed archive with the Apple capability, the Firebase Apple provider including the OAuth code flow for token revocation, deployed rules, a version/build bump, and live-account testing. Do not describe these IPAs as containing the account-lifecycle work. See `docs/account-lifecycle.md`.

The delivered release source is still described by `app-source-manifest.txt`. The unbuilt working tree is described by `app-source-manifest.auth-work.txt`. The default static audit will intentionally report drift between the two until the next build is archived and the release manifest is refreshed.

## Verification

From the repository root:

```bash
(cd release && sha256sum -c SHA256SUMS.txt)
python3 scripts/verify-ipa.py release/*.ipa
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py --manifest release/app-source-manifest.auth-work.txt
```

All four exit 0 against the current worktree: the fourth audits the unbuilt account-lifecycle source through `app-source-manifest.auth-work.txt`. Running `python3 scripts/static-audit.py` without `--manifest` audits the delivered release source and intentionally reports drift while the working tree is ahead. The audit re-hashes the selected manifest, checks git HEAD, and rejects cloud-AI providers, private keys, signing files, and unapproved `.env` files.

## Installation

These IPAs are **unsigned**. A stock iPhone will not install them. Sign with a development or Ad Hoc identity and a profile that includes the device, keeping bundle ID `com.wildcircuits36611.teamhub` so the embedded Firebase/Google configuration remains valid. See `docs/release.md`.

## What is not included

- A signed IPA.
- A provisioning profile or certificate.
- The Firebase plist in source form (it is embedded in the built app, but not distributed as a source file).
- Sign in with Apple, reauthentication, or account deletion. Those are source-only additions after this build.
- Physical-device or live-account evidence.
