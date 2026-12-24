# App Store Submission Runbook — Team Hub 2.0

**Prepared:** 2026-12-23
**App:** Team Hub, version 2.0 (15) (latest uploaded build; source tree 2.0 (11); the workflow sets build = 10 + run number), bundle ID `com.wildcircuits36611.teamhub`
**App Store name:** `FTC Workspace` (iOS only; iPhone and iPad)
**Backend:** Firebase project `wild-circuits-team-hub` (live)
**Repository:** [github.com/absingh-code/ftc-APP-Abhi](https://github.com/absingh-code/ftc-APP-Abhi)

This runbook is the shortest path from the current repository to a Team Hub build in TestFlight and a submitted App Store version. Steps marked **You** need your Apple Developer account or App Store Connect access. Steps marked **Actions** run in GitHub Actions.

## Current status

| Area | Status | Evidence |
|---|---|---|
| App source, unit tests, UI smoke tests, emulator rules | Done; app source frozen at `c3f9b09` | CI run `51422918880` on `2d59f85`: `firebase` passed 176/176, `film-ipa` passed, and the simulator job passed 39 unit-bundle tests (22 general including content safety + 2 native integration + 15 direct onboarding) and 14 UI smoke tests. Only `AppStoreScreenshotTests` failed on the Settings scroll; the fix in `c3f9b09` adds accessibility IDs and controlled drags, and the iPhone screenshot job on `c3f9b09` passed. The full CI rerun on `c3f9b09` was cancelled in the GitHub macOS queue. |
| Live backend | Nearly done | `wild-circuits-team-hub` has Email/Password and Google providers, Firestore rules and index override deployed. App ID `com.wildcircuits36611.teamhub` (Sign in with Apple), Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key are created; save the Firebase Apple provider fields in step 4. |
| Privacy manifest and export-compliance key | Done | `Resources/PrivacyInfo.xcprivacy` and `ITSAppUsesNonExemptEncryption = false` in `Resources/Info.plist`. |
| Signed release pipeline | **Done; build 2.0 (13) uploaded to App Store Connect** | `.github/workflows/app-store.yml` and `scripts/build-app-store-ipa.sh`. Run `51493182234` (run 1, commit `637609b`) lost attempt 1 to the GitHub macOS runner queue (cancelled after 15 minutes with no steps) and failed attempt 2 in `xcodebuild archive`: automatic signing asked Apple for an iOS App Development profile and the team has no registered devices. Commit `f279b68` archives unsigned, ad-hoc signs embedded frameworks and the app with the device entitlements, and cloud-signs at export. Run `51498210424` (run 2, build 12, commit `f279b68`) archived and exported a valid signed IPA but stopped at the `codesign -dv` authority check on macOS 26.6 (no `Authority=` lines, so nothing was uploaded). Commit `7323020` uses `codesign -dvv`. Run `51501641803` (run 3, build 13, commit `7323020`) passed every step and uploaded `FTCTeamHub-2.0-13-app-store.ipa` to App Store Connect on 2026-12-24 (artifact `FTCTeamHub-app-store-3`; SHA-256 `6ee88559…21599349`; `verify-ipa.py --signed` PASS, 29 checks). The four Apple secrets and the Firebase plist secret are set in GitHub (verified 2026-12-24). **Build 2.0 (14):** after device testing of build 13, commit `32f2b9d` added bundled in-app legal documents with a first-launch Agree gate and Create Account checkbox, mailto contact to `ftc36611@gmail.com`, Mentor and Coach roles, a single-line invite role list, display-name capture, an invite link card and a parts catalog picker. Run `51517258062` (run 4, build 14, commit `32f2b9d`) was cancelled in the 15-minute macOS queue on attempt 1 and passed every step on attempt 2, uploading `FTCTeamHub-2.0-14-app-store.ipa` (artifact `FTCTeamHub-app-store-4`; SHA-256 `be0280dc…d450e8`; `verify-ipa.py --signed --version 2.0 --build 14` PASS; the three `legal-*.md` files are inside the IPA bundle). **Build 2.0 (15):** run `51524324170` (run 5, attempt 2, commit `27fce07`) uploaded `FTCTeamHub-2.0-15-app-store.ipa` (artifact `FTCTeamHub-app-store-5`; SHA-256 `cca02cb2…ca3ba9`; `verify-ipa.py --signed --version 2.0 --build 15` PASS). The later security pass on `main` changes the Swift client and Firestore rules; archive that commit in Xcode or run this workflow for a build with those fixes. |
| 6.9-inch iPhone, 6.3-inch iPhone and 13-inch iPad screenshots | Done and reviewed; upload in App Store Connect | Workflow run `51435711687` on commit `c3f9b09` (iPhone 17 Pro Max, iPhone 17 Pro, iPad Pro 13-inch (M5); iOS 26.5, Xcode 26.6; 10 PNGs per set, 30 total) in `docs/app-store/screenshots/`. New captures: `09-sign-in-legal-light` and `10-settings-about-light`; `02` and `08` refreshed. Provenance in [`screenshots/README.md`](screenshots/README.md). |
| Paid Apple Developer Program membership | **Active** | Team ID copied; App ID `com.wildcircuits36611.teamhub` (with Sign in with Apple), Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key are created. The App Store Connect Admin Team API key is created and the four GitHub secrets are set (verified 2026-12-24). |
| App Store Connect app record, TestFlight and App Review | **In progress** | The accepted upload confirms an app record exists for `com.wildcircuits36611.teamhub`; confirm the name is `FTC Workspace` and platform iOS only (keep macOS unchecked; the app is offered on Apple silicon Macs as Designed for iPad). Check **TestFlight** for build **2.0 (15)** after processing (about 10–30 minutes). Redeploy Firestore rules first (`firebase deploy --only firestore:rules`) so the Mentor/Coach roles and the security hardening (revoke timestamps, stale-invite rejection, task/note schema, approver identity) are live. |
| Physical-device and live-account testing | **Build 13 tested; build 15 retest needed** | The owner tested build 2.0 (13) on TestFlight and confirmed sign-in, verification email, code join and delete account worked; the issues found were fixed in commit `32f2b9d`, and `27fce07` added the remaining legal, role, catalog and name fixes. Install build 2.0 (15) from TestFlight and retest the matrix in step 6. Archive the security-pass commit in Xcode (or run the signed workflow) for a build with the latest client security fixes, after redeploying Firestore rules. |

Do **not** submit the 1.5 (10) archives in `release/`. They do not contain Team Hub 2.0, Sign in with Apple, account deletion, the live Firebase config or the recent design pass.

## 1. Confirm your paid Apple Developer membership and copy the Team ID — You

1. Sign in at [developer.apple.com/account](https://developer.apple.com/account/) with the Apple ID that owns your paid Apple Developer Program membership.
2. Open **Membership Details** and copy the 10-character **Team ID**. You need it for the GitHub secret `FTCTEAMHUB_APPLE_TEAM_ID` in step 3 and for the Firebase Apple provider in step 4.
3. If Apple shows an expired or pending membership, finish renewal or the enrollment steps at [developer.apple.com/programs/enroll](https://developer.apple.com/programs/enroll/).
4. You do **not** need to open Xcode first. GitHub Actions builds, signs and uploads the app in step 5. Xcode is optional for local simulator runs, device testing, or **Generate Privacy Report**.

## 2. Create the App Store Connect app record — You

In [App Store Connect](https://appstoreconnect.apple.com/) → **Apps** → **+** → **New App**:

| Field | Value |
|---|---|
| Platform | iOS only (do not tick macOS) |
| App name | `FTC Workspace` (if taken, use `FTC Workspace: Team Hub`) |
| Primary language | English (U.S.) |
| Bundle ID | `com.wildcircuits36611.teamhub` (if it is not listed, create the App ID first in step 4) |
| SKU | `wildcircuits-teamhub-2` (or another unique internal value) |
| User access | Full Access |

The app record must exist before the first upload from GitHub Actions. App Store Connect cannot create the record through the App Store Connect API.

Select **iOS only**. Do not tick **macOS**: a separate macOS platform needs a macOS build and Mac screenshots. The iPad app is still offered on Apple silicon Macs through the Mac App Store as **Designed for iPad** (see Pricing and Availability → iPhone and iPad Apps on Apple Silicon Mac).

## 3. Create an App Store Connect API key and add GitHub secrets — You

The signed workflow uses Xcode cloud signing with an App Store Connect **Team Key** that has the **Admin** role. A local distribution certificate is not needed. An Individual key or an App Manager key may fail the cloud-signing step.

1. In App Store Connect → **Users and Access** → **Integrations** → **App Store Connect API** → **Team Keys**, click **+**.
2. Name it `Team Hub GitHub Actions`, choose the **Admin** role, and generate it.
3. Copy the **Key ID** and **Issuer ID**. Download the `.p8` file once; Apple does not let you download it again.
4. In GitHub → repository **Settings** → **Secrets and variables** → **Actions**, add these four repository secrets:

| Secret name | Value |
|---|---|
| `FTCTEAMHUB_APPLE_TEAM_ID` | The 10-character Team ID from step 1 |
| `FTCTEAMHUB_ASC_KEY_ID` | The Key ID from the API key |
| `FTCTEAMHUB_ASC_ISSUER_ID` | The Issuer ID (UUID) from App Store Connect |
| `FTCTEAMHUB_ASC_PRIVATE_KEY_P8` | Base64 of the `.p8` file (raw file content is also accepted) |

On Windows PowerShell, create the base64 text for the last secret with the downloaded file path:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\Downloads\AuthKey_XXXXXXXXXX.p8")) | Set-Clipboard
```

Paste it into `FTCTEAMHUB_ASC_PRIVATE_KEY_P8`. Delete the downloaded `.p8` from your Downloads folder after you store it safely in a password manager or another safe place outside the repository.

The existing secret `FTCTEAMHUB_FIREBASE_PLIST_BASE64` is already set in GitHub and is optional. The tracked live Firebase client plist in `Resources/` is used when that secret is absent. All four Apple secrets are now set (verified 2026-12-24). Keep the `.p8` private key out of chat, issues and commits. You can now trigger **App Store signed release** (step 5).

Never commit a `.p8`, `.p12`, `.mobileprovision` or service-account file. `python3 scripts/static-audit.py` rejects them.

## 4. Enable Sign in with Apple — You

Sign in with Apple is required because the app also offers Google sign-in. The source code and entitlements are already present. The App ID, Services ID and Sign in with Apple key are created; save the Firebase Apple provider fields below.

### Apple Developer portal

1. Open [Certificates, Identifiers & Profiles → Identifiers](https://developer.apple.com/account/resources/identifiers/list).
2. Select `com.wildcircuits36611.teamhub`. If it does not exist, create an explicit App ID with that bundle ID.
3. Enable **Sign in with Apple**, click **Configure**, and make this App ID the primary App ID. Save.

### Firebase Authentication

1. Open the Firebase console for `wild-circuits-team-hub` → **Authentication** → **Sign-in method** → **Apple**.
2. Enable the provider.
3. To let account deletion revoke Apple tokens automatically, create an Apple **Services ID** (for example `com.wildcircuits36611.teamhub.web`) and a **Sign in with Apple key** in the Apple Developer portal, then fill in the Firebase Apple provider:
   - Services ID: `com.wildcircuits36611.teamhub.web`
   - Apple Team ID: your 10-character Team ID
   - Key ID and private key: from the **Sign in with Apple key** (this is a different key from the App Store Connect API key)
   - Return URL: `https://wild-circuits-team-hub.firebaseapp.com/__/auth/handler`
4. Save.

Without the Services ID and key, native iOS Apple sign-in still works, but account deletion cannot revoke the Apple token automatically and shows the manual-removal notice. Configure the full setup before review.

Commits `32f2b9d`, `27fce07` and the security pass changed the Firestore rules (Mentor and Coach coordinators, invitation roles and approvers, then legacy finance record list restriction, `revokedAt` invite checks, task/note schema, checklist sign-off lock and readiness pairing). Redeploy them once before testing builds from `32f2b9d` onward: run `firebase deploy --only firestore:rules` from the repository root for project `wild-circuits-team-hub`. No index change is needed. GitHub shows 0 open Dependabot, secret-scanning and code-scanning alerts: 4 code-scanning alerts closed as fixed and 3 false-positive re-scan carryovers were dismissed with emulator test evidence.

## 5. Build and upload the signed build — Actions

You do not need to open Xcode first. The signed workflow builds, verifies and uploads the app from GitHub. Open Xcode only if you want to test locally on a Mac or run **Generate Privacy Report**.

1. Open GitHub → **Actions** → **App Store signed release** → **Run workflow**.
2. Keep **Upload the signed build to App Store Connect / TestFlight** checked.
3. Leave **build number** blank. The workflow uses `10 + run number`, so every upload gets a unique build number (run 5 was build `15`). You can type a number to override it. If the job is cancelled after about 15 minutes with no steps, click **Re-run failed jobs** to keep the same build number.
4. Start the workflow and wait 30–60 minutes.

The workflow:

- validates the four Apple secrets;
- writes the API key to a temporary folder and removes it at the end;
- archives `FTCTeamHub` unsigned (XcodeGen writes a development signing identity for iOS app targets, and a development profile needs a registered device);
- ad-hoc signs the embedded frameworks and the app with the device entitlements, so the Sign in with Apple entitlement survives the re-sign at export;
- exports and cloud-signs the App Store IPA with the App Store Connect API key and the `app-store-connect` export method (`Apple Distribution`; no local certificate or device needed);
- verifies the exported IPA: signature, Apple Distribution authority, Team ID, bundle ID, embedded framework signatures, Sign in with Apple entitlement, embedded provisioning profile, privacy manifest and Firebase configuration;
- runs `scripts/verify-ipa.py --signed`;
- uploads the signed IPA to App Store Connect;
- stores the signed IPA, logs, `sha256.txt`, `commit.txt` and `release.txt` as the artifact `FTCTeamHub-app-store-<run number>`.

To test signed export without uploading, run the workflow with **Upload** unchecked. To test the pipeline before the app record exists, leave **Upload** unchecked.

If the run fails:

| Failure | Fix |
|---|---|
| Job cancelled after about 15 minutes and no step ran | GitHub had no free macOS runner (capacity limits on macOS arm64 pools). Click **Re-run all jobs**; do not change secrets. The screenshot run needed five attempts. |
| `Your team has no devices from which to generate a provisioning profile` or `No profiles for 'com.wildcircuits36611.teamhub' were found ... iOS App Development` | Xcode tried to create a development profile. Runs on `f279b68` or later archive unsigned and cloud-sign at export; make sure the run uses `main` at `f279b68` or later. |
| Missing secrets | Add all four secrets in step 3. |
| Cloud signing permission error | Confirm the API key is a **Team Key** with the **Admin** role. Delete and recreate the key if it is an Individual key or has a lower role. |
| `Authority=...` missing from `ipa-codesign.txt` on macOS 26.6 | `codesign -dv` prints only a short summary. Runs on `7323020` or later use `codesign -dvv`, which prints the certificate chain. |
| No suitable application records were found | Create the App Store Connect app record in step 2 with the exact bundle ID. |
| Entitlement or capability error | Finish step 4, then run the workflow again. Xcode regenerates the profile from the App ID. |

## 6. Test with TestFlight — You

1. In App Store Connect → **TestFlight**, open build **2.0 (15)** (uploaded by run `51524324170`) after it finishes processing (about 10–30 minutes). Builds archived from the security-pass commit contain the latest client security fixes; redeploy Firestore rules before testing them.
2. If App Store Connect asks about encryption, confirm that the app uses only exempt encryption. `Info.plist` already sets `ITSAppUsesNonExemptEncryption` to `false`.
3. Add your Apple ID as an internal tester. Install Team Hub from TestFlight on an iPhone and an iPad running iOS/iPadOS 17 or later.
4. Test these flows and record any failure:

| Area | Checks |
|---|---|
| Sign-in | Sign in with Apple (including private relay if available), Google, and email/password; email verification and password reset |
| Teams | Create a team, invite member/scout/viewer/mentor/coach, share the invite link or workspace code, join, promote a member, revoke access |
| Legal and contact | First-launch Agree gate, Create Account name and agreement checkbox, in-app Privacy Policy and Terms of Use, Mail to ftc36611@gmail.com |
| Parts catalog | Finance, Procurement and Part Plan pick a goBILDA/REV/AndyMark/TETRIX part and fill vendor, part number and estimated cost |
| Roles and finance | Coordinators (administrator, coach, mentor) see Operations and finance; member/scout/viewer cannot open finance records |
| Offline | Reopen cached non-finance data offline; confirm coordinator workspaces require an online role check |
| Moderation | Report a chat message, block and unblock a teammate, remove a reported message as a coordinator |
| Account deletion | Delete a member account; delete a sole administrator account after handoff; confirm the Apple revocation path |
| Device features | QR scanner, film import/playback, optional local assistant; large text and VoiceOver; iPad layout |
| Notifications/links | Open an invite link (`ftcteamhub://join?code=...`), share an invitation, copy the workspace code |

`docs/app-store/README.md`, [`../signed-build.md`](../signed-build.md) and [`../account-lifecycle.md`](../account-lifecycle.md) have the full checklist.

## 7. Fill in the App Store listing — You

Use [`app-store-listing.md`](app-store-listing.md) for the name, subtitle, promotional text, description, keywords, URLs, category and copyright. Use the **App Privacy answers** table in [`README.md`](README.md). Use [`review-notes.md`](review-notes.md) for App Review notes.

### Screenshots

Workflow run [`51435711687`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51435711687) on commit `c3f9b09` (Xcode 26.6, iOS 26.5) ran `UITests/AppStoreScreenshotTests.swift` on iPhone 17 Pro Max (6.9-inch), iPhone 17 Pro (6.3-inch Dynamic Island medium) and iPad Pro 13-inch (M5), set the simulator clock to 9:41, and exported ten captures per device: the eight earlier screens plus `09-sign-in-legal-light` (sign-in with the legal consent footer) and `10-settings-about-light` (Settings Legal & Support and About credit); `02-match-day-brief-dark` and `08-team-access-light` were refreshed. The iPhone job passed on attempt 2 (285.933 s), the medium iPhone job passed on attempt 4 (288.654 s), and the iPad job passed on attempt 5 (177.074 s); earlier queued jobs were cancelled after 15 minutes in the GitHub macOS runner queue. All 30 PNGs were reviewed before commit; details are in [`screenshots/README.md`](screenshots/README.md). The files live in:

- `docs/app-store/screenshots/iphone/` — iPhone 17 Pro Max: 1320 × 2868 pixels (10 files)
- `docs/app-store/screenshots/iphone-medium/` — iPhone 17 Pro: 1206 × 2622 pixels (10 files)
- `docs/app-store/screenshots/ipad/` — iPad Pro 13-inch (M5): 2064 × 2752 pixels (10 files)

Upload the ten images of each set in filename order to the matching slots in App Store Connect. Apple's current screenshot specifications list the iPhone Dynamic Island **medium** display and the iPad **13-inch** display as required, so the 6.3-inch and iPad sets are the mandatory ones; the 6.9-inch large set is an optional additional set that showcases the largest screen. Review the current images again before upload and re-run the workflow after any UI change.

The captures use the labeled fixture workspace (`--ui-testing-workspace`, `--ui-testing-membership`) and contain no real student data. They show the real app UI in the simulator, not a signed build. Run **App Store screenshots** again after any UI change and replace the files.

### App Privacy, rating and pricing

- **App Privacy:** follow section 3 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md). The app manifest declares six types under **Data Linked to You**, purpose **App Functionality**, not used for tracking: Name, Email Address, Other Financial Info, Emails or Text Messages, Other User Content, User ID. The app has no phone feature. Bundled SDK manifests (FirebaseAuth 12.6.0, Firestore, GoogleSignIn 9.0.0) add SDK-declared rows (including Phone Number, Coarse Location, Device ID, Other Usage Data, Other Data Types for GoogleSignIn, and Other Diagnostic Data for Firebase) that are listed in the guide; confirm them with the Xcode Privacy Report. No ads or tracking SDKs. Film and Local Assistant processing stays on device.
- **Age rating:** complete the current questionnaire. Expect a teen rating (13+ in the current system) because the app includes private team chat and user-generated content. Do not choose the Kids Category. The app has no gambling, contests, medical information or unrestricted web browsing.
- **Pricing:** Free; no in-app purchases; no ads.
- **Category:** Primary Productivity; Secondary Education is optional.
- **Availability:** choose the countries or regions where you want the app available.

### Review demo accounts

App Review needs working credentials and a workspace with sample data. The repository does not contain them and must not contain them.

1. Before submitting, create two dedicated accounts in the app (or in Firebase Authentication) and mark their email addresses verified:
   - a coordinator/administrator account for the full workspace and finance screens;
   - a member account for the restricted-finance view.
2. Sign in as the coordinator, create a workspace with a simple code, invite the member account, accept the invitation, and add sample tasks, scouting reports, inventory, a robot issue, a meeting and finance rows.
3. Put both email/password pairs, the workspace code, your review contact name, email and phone number, and the notes from [`review-notes.md`](review-notes.md) into **App Review Information** in App Store Connect.
4. Do not put the credentials in this repository, screenshots, commit messages or public issues.

## 8. Submit for review — You

1. In App Store Connect, open version **2.0**.
2. Select the processed build from TestFlight.
3. Complete **App Privacy**, **Age Rating**, **Pricing**, **Availability** and **App Review Information**.
4. Choose **Manually release this version** so you control the release date after approval.
5. Click **Add for Review**, then **Submit to App Review**.
6. After approval, release the version manually.

## Remaining repository-side hardening (not required for first review)

- Enable Firebase App Check for production before public launch.
- Run Xcode **Generate Privacy Report** from the signed archive and compare bundled SDK manifests with the App Privacy answers.
- After the first live account tests, record the evidence in [`README.md`](README.md) and [`../release.md`](../release.md).
