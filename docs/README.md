# Wild Circuits Team Hub — Documentation

Source tree: 2.0 (11) on `main`. CI run `51236013009` (commit `07595fb`, December 23 Obsidian & Titanium launch pass) builds two unsigned 2.0 (11) IPAs and passes all four jobs (38 tests in the unit bundle: 21 general + 2 native integration + 15 direct onboarding tests; 14 UI smoke tests; 176/176 emulator tests). The files in `release/` remain the 1.5 (10) archives from `bc05ca7`. On 2026-12-24 the signed release workflow uploaded Team Hub 2.0 (13) to App Store Connect (run `51501641803`, commit `7323020`, artifact `FTCTeamHub-app-store-3`). Portfolio narrative: [`../portfolio/README.md`](../portfolio/README.md).

Start with the release report, then use the requirement checklist to see exactly what is and is not implemented.

| Document | What it answers |
|---|---|
| [release-report.md](release-report.md) | Artifacts, checksums, CI provenance, verification evidence, internal review, blockers |
| [implementation-checklist.md](implementation-checklist.md) | Every master-spec section 1–57 mapped to a status and evidence |
| [known-limitations.md](known-limitations.md) | What is missing or unverified, and why |
| [operations.md](operations.md) | Finance, procurement, part plan, meetings, money math, permissions and verification |
| [signed-build.md](signed-build.md) | Bundle ID, entitlements, Apple capability, Firebase plist, provisioning, and exact Xcode signed-IPA steps |
| [release.md](release.md) | Build, sign, test, CI, install, and verification commands |
| [architecture.md](architecture.md) | Layers, auth, workspace, offline queue, provider client, assistant, security |
| [design-system.md](design-system.md) | Color, type, spacing, components, motion, accessibility |
| [schema.md](schema.md) | SwiftData entities, Firestore paths, record kinds, rules, limits |
| [data-provenance.md](data-provenance.md) | Source of every data class, freshness, missing-vs-zero, live API check |
| [migration.md](migration.md) | Legacy stores, export formats, emulator restore, production migration outline |
| [assistant.md](assistant.md) | On-device model paths, privacy, models, failure modes, evaluation gaps |
| [app-store/README.md](app-store/README.md) | App Store readiness audit, App Review guideline cross-check, blocking work before submission |
| [app-store/submission-runbook.md](app-store/submission-runbook.md) | Step-by-step App Store path: Apple enrollment, App Store Connect record, API-key secrets, signed workflow, TestFlight checklist, screenshots, App Review |
| [app-store/privacy-policy.md](app-store/privacy-policy.md) | Public privacy policy matching the app privacy manifest, with GDPR/CCPA rights and retention rules |
| [app-store/terms-of-use.md](app-store/terms-of-use.md) | Public Terms of Use for the 100% free team workspace |
| [app-store/support.md](app-store/support.md) | Support page and common questions |
| [../APP_STORE_SUBMISSION_GUIDE.md](../APP_STORE_SUBMISSION_GUIDE.md) | Centralized URL checklist, full legal text, App Privacy nutrition label answers, review notes and demo-credential guidance |
| [app-store/app-store-listing.md](app-store/app-store-listing.md) | App Store Connect listing, screenshot plan, privacy answers |
| [app-store/review-notes.md](app-store/review-notes.md) | Reviewer access and test instructions template |
| [app-store/apple-developer-cider.md](app-store/apple-developer-cider.md) | Cider grant checklist and draft submission; Apple Developer enrollment and signed-build handoff |
| [remaining-plan.md](remaining-plan.md) | Ranked plan for remaining master-prompt domains |
| [app-overview.md](app-overview.md) | Previous pre-portfolio 2.0 source README, preserved for reference |
| [source-inventory.md](source-inventory.md) | Repo/branch forensics, chosen base, legacy parity decisions |
| [screenshots/README.md](screenshots/README.md) | Provenance and index of the 24 internal CI captures |
| [app-store/screenshots/README.md](app-store/screenshots/README.md) | Provenance and upload order of the App Store iPhone and iPad screenshot sets |

## Verify this package

```bash
python3 scripts/verify-ipa.py release/*.ipa
python3 scripts/swift-sanity.py
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py
```

All checks should exit 0.

- `verify-ipa.py` proves the archives are real unsigned arm64 iOS device builds with the declared bundle/version/min-OS and embedded Firebase/Google configuration.
- `static-audit.py` re-hashes the 79-file 2.0 app-target manifest (`release/app-source-manifest.2.0.txt`) and checks the release settings, privacy manifest, export key, opaque icon, rules markers, onboarding seam, direct onboarding tests, invite URL scheme, slim `HubMark`, the obsidian launch screen and text-free orb splash, launch-only gradients, tilt-free press feedback, the new palette tokens, monochrome Obsidian default, Appearance studio, Hub navigation guard, the 24 internal-screenshot set, the App Store signed-release workflow and export template, the App Store screenshot workflow, the App Store iPhone large, iPhone medium and iPad screenshot sets (filenames and pixel sizes), docs and secret scan. `--self-test` proves the forbidden-file scan actually catches a `.p8`/`.env` fixture.

## Release artifacts

| File | SHA-256 |
|---|---|
| `release/FTCTeamHub-1.5-10-xcode27-unsigned.ipa` | `c85ad3edc903404036c5d729f0e0ba09ab9aba915e6382345fa98aa39f7ee6f5` |
| `release/FTCTeamHub-1.5-10-xcode26-unsigned.ipa` | `98d351fc892459e55734e1f2c2b7ee2288bb3910b6eb22cc3805d29cd31e2aa0` |

Both are unsigned. Installing requires a signing identity and a provisioning profile; see [release.md](release.md). CI run `51236013009` (commit `07595fb`) built two unsigned 2.0 (11) IPAs as GitHub Actions artifacts (not committed to `release/`) with 38 unit-bundle tests, 14 UI smoke tests and 176/176 emulator tests passing; both artifacts were downloaded and passed `verify-ipa.py` with matching `sha256.txt`. Earlier run `50932046680` (commit `19e5d12`) passed with 38 unit-bundle tests, 13 UI smoke tests and 176/176 emulator tests, and run `50586177643` (commit `bac18cc`) built two unsigned 2.0 (11) IPAs verified with the embedded `wild-circuits-team-hub` plist, Google URL scheme, privacy manifest and export-compliance key.

## Status in one paragraph

The delivered 1.5 app compiles, archives, and passes 14 app unit + 1 native integration test, 10 UI, and 9 Firebase rules/collaboration tests. Both 1.5 IPAs are verified as genuine unsigned arm64 iOS builds. Team Hub 2.0 (11) now compiles and passes CI on macOS: run `50586177643` (commit `bac18cc`) passes all four jobs with 20 unit tests, 2 native integration tests, 10 UI smoke tests and 176/176 Firebase emulator tests, and builds two verified unsigned 2.0 IPAs; the latest run `50932046680` (commit `19e5d12`) passes all four jobs with 38 unit-bundle tests, 13 UI smoke tests, 176/176 emulator tests and 23 refreshed captures from run `50910349742`. The repository was renamed to `absingh-code/ftc-APP-Abhi`; old links redirect, and the Privacy Policy, Support and issue URLs returned HTTP 200 on 2026-12-20. The live shared backend `wild-circuits-team-hub` is provisioned, its rules are deployed, and it was smoke-tested through REST (verified email/password workspace creation and chat; test data deleted). **Still missing:** the Firebase Apple provider, live interactive Google/Apple/email and account-deletion tests, physical-device tests, uploading the submission screenshots and the App Store Connect listing. The app was not installed on a physical device. The signed release workflow now works: run `51501641803` (run 3, build 13, commit `7323020`) archived unsigned, cloud-signed at export, passed `codesign -dvv` and `verify-ipa.py --signed`, and uploaded the signed 2.0 (13) IPA to App Store Connect on 2026-12-24; TestFlight processing and device testing of that build are still open. Full robot revisions, outreach, a document library, a rulebook library and shared film upload remain open. Details are in [app-store/README.md](app-store/README.md), [known-limitations.md](known-limitations.md), [operations.md](operations.md) and [account-lifecycle.md](account-lifecycle.md).
