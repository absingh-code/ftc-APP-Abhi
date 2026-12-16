# Wild Circuits Team Hub — Documentation

Source tree: 2.0 (11) on `main`, based on commit `bc05ca7945c72a7d5e149bec4caf4617fb324b05` plus the 2.0 source/App Store readiness commit `c1553ce` and the portfolio merge. Delivered binaries: 1.5 (10) from `bc05ca7`; no 2.0 archive or IPA exists yet. Portfolio narrative: [`../portfolio/README.md`](../portfolio/README.md).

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
| [app-store/privacy-policy.md](app-store/privacy-policy.md) | Public privacy policy draft matching the app privacy manifest |
| [app-store/support.md](app-store/support.md) | Support page and common questions |
| [app-store/app-store-listing.md](app-store/app-store-listing.md) | App Store Connect listing, screenshot plan, privacy answers |
| [app-store/review-notes.md](app-store/review-notes.md) | Reviewer access and test instructions template |
| [remaining-plan.md](remaining-plan.md) | Ranked plan for remaining master-prompt domains |
| [app-overview.md](app-overview.md) | Previous pre-portfolio 2.0 source README, preserved for reference |
| [source-inventory.md](source-inventory.md) | Repo/branch forensics, chosen base, legacy parity decisions |
| [screenshots/README.md](screenshots/README.md) | Provenance and index of the 17 CI captures |

## Verify this package

```bash
cd FTCTeamHub
python3 scripts/verify-ipa.py release/*.ipa
python3 scripts/static-audit.py --self-test
python3 scripts/static-audit.py
```

Both audits should exit 0.

- `verify-ipa.py` proves the archives are real unsigned arm64 iOS device builds with the declared bundle/version/min-OS and embedded Firebase/Google configuration.
- `static-audit.py` re-hashes the selected app-target manifest (68 files for the delivered release, 70 for the post-release auth work), checks the release settings and git HEAD, and rejects cloud-AI providers, private keys, signing files, and unapproved `.env` files. `--self-test` proves the forbidden-file scan actually catches a `.p8`/`.env` fixture.

## Release artifacts

| File | SHA-256 |
|---|---|
| `release/FTCTeamHub-1.5-10-xcode27-unsigned.ipa` | `c85ad3edc903404036c5d729f0e0ba09ab9aba915e6382345fa98aa39f7ee6f5` |
| `release/FTCTeamHub-1.5-10-xcode26-unsigned.ipa` | `98d351fc892459e55734e1f2c2b7ee2288bb3910b6eb22cc3805d29cd31e2aa0` |

Both are unsigned. Installing requires a signing identity and a provisioning profile; see [release.md](release.md).

## Status in one paragraph

The delivered 1.5 app compiles, archives, and passes 14 app unit + 1 native integration test, 10 UI, and 9 Firebase rules/collaboration tests. Both IPAs are verified as genuine unsigned arm64 iOS builds. The 2.0 source adds Sign in with Apple, account deletion, coordinator-only finance, procurement/part plan, meetings, any-team workspace creation and code-based invites, and a rebuilt editorial Home/Hub/Operations layer; its Firebase suite has 174 passing tests (14 collaboration + 160 edge cases) and its Swift source passes structural checks. **No 2.0 binary, simulator capture or device test exists yet**, so the 2.0 UI and flows are source-written, not compiled or shipped. The app was not installed on a physical device, was not signed, and was not exercised with live Google/Firebase accounts or a real scrimmage. Full robot revisions, outreach, a document library, a rulebook library and shared film upload remain open. Details are in [known-limitations.md](known-limitations.md), [operations.md](operations.md) and [account-lifecycle.md](account-lifecycle.md).
