# App Store Submission Runbook — Team Hub 2.0

**Start here:** [`publish-2.0.md`](publish-2.0.md) is the single start-to-finish checklist. This runbook keeps the detailed setup reference (Xcode fallback, API keys, TestFlight checks).

**Prepared:** 2026-12-23 (updated 2026-12-24)
**App:** Team Hub, version 2.0 (16) (source tree and next build; latest uploaded build 2.0 (15); the signed workflow sets build = 10 + run number, so run 6 also builds 16), bundle ID `com.wildcircuits36611.teamhub`
**App Store name:** `FTC Workspace` (iOS only; iPhone and iPad)
**Backend:** Firebase project `wild-circuits-team-hub` (live)
**Repository:** [github.com/absingh-code/ftc-APP-Abhi](https://github.com/absingh-code/ftc-APP-Abhi)

This runbook is the shortest path from the current repository to a Team Hub build in TestFlight and a submitted App Store version. Steps marked **You** need your Apple Developer account or App Store Connect access. Steps marked **Actions** run in GitHub Actions.

## Current status

| Area | Status | Evidence |
|---|---|---|
| App source, unit tests, UI smoke tests, emulator rules | Source done; `main` is 2.0 (16); emulator rules pass 189/189 | Commits `767adad`, `b365a14` and `4fd9ff8` harden the Firestore rules and client (legacy finance record list, practice readiness pairing, checklist sign-off lock, approver identity, task and note schema, revoke timestamps, stale-invite rejection). 189/189 emulator tests pass. CI run `51538465792` on `4fd9ff8`: `firebase` (189 tests), `film-ipa` and `ipa` passed. The `simulator` job was cancelled in the GitHub macOS runner queue on attempts 1–3 (0 steps); attempt 4 ran on 2026-12-24 and passed 41 unit tests and 14 UI smoke tests, but `AppStoreScreenshotTests.testCaptureAppStoreScreenshots` captured all 10 screens in 214 s and exceeded the 180 s test allowance, so the job failed. `scripts/test-ios.sh` now allows 420 s per test. Run `51621483091` on `8a8623a` (the allowance fix): `firebase` passed and the `simulator` job passed on attempt 2 (41 unit tests and 15 UI tests, 0 failures, `** TEST SUCCEEDED **`); the unsigned `ipa` and `film-ipa` jobs were cancelled in the GitHub macOS runner queue. |
| Live backend | Firestore rules deployed 2026-12-24; Apple provider pending | `wild-circuits-team-hub` has Email/Password and Google providers, Firestore rules and index override deployed. The security-pass rules from `4fd9ff8` were deployed on 2026-12-24 15:02 UTC (ruleset `3e605f0f-a46e-4292-bbe6-b9152bbe0fda`); the live ruleset matches `firebase/firestore.rules` byte for byte (35,478 bytes). App ID `com.wildcircuits36611.teamhub` (Sign in with Apple), Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key are created; save the Firebase Apple provider fields in step 4. |
| Privacy manifest and export-compliance key | Done | `Resources/PrivacyInfo.xcprivacy` and `ITSAppUsesNonExemptEncryption = false` in `Resources/Info.plist`. |
| Signed release pipeline | **Working; builds 13–15 uploaded; build 16 next** | `.github/workflows/app-store.yml` and `scripts/build-app-store-ipa.sh`. Run `51493182234` (run 1, commit `637609b`) lost attempt 1 to the GitHub macOS runner queue (cancelled after 15 minutes with no steps) and failed attempt 2 in `xcodebuild archive`: automatic signing asked Apple for an iOS App Development profile and the team has no registered devices. Commit `f279b68` archives unsigned, ad-hoc signs embedded frameworks and the app with the device entitlements, and cloud-signs at export. Run `51498210424` (run 2, build 12, commit `f279b68`) archived and exported a valid signed IPA but stopped at the `codesign -dv` authority check on macOS 26.6 (no `Authority=` lines, so nothing was uploaded). Commit `7323020` uses `codesign -dvv`. Run `51501641803` (run 3, build 13, commit `7323020`) passed every step and uploaded `FTCTeamHub-2.0-13-app-store.ipa` to App Store Connect on 2026-12-24 (artifact `FTCTeamHub-app-store-3`; SHA-256 `6ee88559…21599349`; `verify-ipa.py --signed` PASS, 29 checks). The four Apple secrets and the Firebase plist secret are set in GitHub (verified 2026-12-24). **Build 2.0 (14):** after device testing of build 13, commit `32f2b9d` added bundled in-app legal documents with a first-launch Agree gate and Create Account checkbox, mailto contact to `ftc36611@gmail.com`, Mentor and Coach roles, a single-line invite role list, display-name capture, an invite link card and a parts catalog picker. Run `51517258062` (run 4, build 14, commit `32f2b9d`) was cancelled in the 15-minute macOS queue on attempt 1 and passed every step on attempt 2, uploading `FTCTeamHub-2.0-14-app-store.ipa` (artifact `FTCTeamHub-app-store-4`; SHA-256 `be0280dc…d450e8`; `verify-ipa.py --signed --version 2.0 --build 14` PASS; the three `legal-*.md` files are inside the IPA bundle). **Build 2.0 (15):** run `51524324170` (run 5, attempt 2, commit `27fce07`) uploaded `FTCTeamHub-2.0-15-app-store.ipa` (artifact `FTCTeamHub-app-store-5`; SHA-256 `cca02cb2…ca3ba9`; `verify-ipa.py --signed --version 2.0 --build 15` PASS). The later security pass on `main` changes the Swift client and Firestore rules; archive that commit in Xcode or run this workflow for a build with those fixes. |
| 6.9-inch iPhone, 6.3-inch iPhone and 13-inch iPad screenshots | Done and reviewed; upload in App Store Connect | Workflow run `51435711687` on commit `c3f9b09` (iPhone 17 Pro Max, iPhone 17 Pro, iPad Pro 13-inch (M5); iOS 26.5, Xcode 26.6; 10 PNGs per set, 30 total) in `docs/app-store/screenshots/`. New captures: `09-sign-in-legal-light` and `10-settings-about-light`; `02` and `08` refreshed. Provenance in [`screenshots/README.md`](screenshots/README.md). |
| Paid Apple Developer Program membership | **Active** | Team ID copied; App ID `com.wildcircuits36611.teamhub` (with Sign in with Apple), Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key are created. The App Store Connect Admin Team API key is created and the four GitHub secrets are set (verified 2026-12-24). |
| App Store Connect app record, TestFlight and App Review | **In progress** | The accepted upload confirms an app record exists for `com.wildcircuits36611.teamhub`; confirm the name is `FTC Workspace` and platform iOS only (keep macOS unchecked; the app is offered on Apple silicon Macs as Designed for iPad). The Firestore security-pass rules are live. After build **2.0 (16)** uploads, check **TestFlight** for it after processing (about 10–30 minutes). |
| Physical-device and live-account testing | **Build 13 tested; build 16 retest needed** | The owner tested build 2.0 (13) on TestFlight and confirmed sign-in, verification email, code join and delete account worked; the issues found were fixed in commit `32f2b9d`, and `27fce07` added the remaining legal, role, catalog and name fixes. Build 2.0 (15) was uploaded but not retested. Build **2.0 (16)** contains the security-pass client and rules fixes; install it from TestFlight and run the step 6 checks. |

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

Commits `32f2b9d`, `27fce07` and the security pass changed the Firestore rules (Mentor and Coach coordinators, invitation roles and approvers, then legacy finance record list restriction, `revokedAt` invite checks, task/note schema, checklist sign-off lock and readiness pairing). The updated rules from `4fd9ff8` are live on `wild-circuits-team-hub` (deployed 2026-12-24 15:02 UTC; ruleset `3e605f0f-a46e-4292-bbe6-b9152bbe0fda`, identical to `firebase/firestore.rules`). No index change is needed. GitHub shows 0 open Dependabot, secret-scanning and code-scanning alerts: 4 code-scanning alerts closed as fixed and 3 false-positive re-scan carryovers were dismissed with emulator test evidence.

## 5. Build and upload the signed build 2.0 (16) — You or Actions

`main` is pinned to **2.0 (16)**. Both options below upload build **16**. Use one option only: App Store Connect rejects a second upload with the same build number.

**Recommended: Option A (GitHub Actions).** It already built, signed and uploaded builds 13–15 with the App Store Connect API key and needs no Mac, local Xcode setup or registered device. Use Option B only if you prefer to archive on the Mac.

### Option A — GitHub Actions (no Mac needed; used for builds 13–15)

1. Open GitHub → **Actions** → **App Store signed release** → **Run workflow**. Select branch `main`.
2. Keep **Upload the signed build to App Store Connect / TestFlight** checked.
3. Leave **build number** blank. The workflow uses `10 + run number`, so the next run (run 6) builds `2.0 (16)`. You can also type `16`. If the job is cancelled after about 15 minutes with no steps, click **Re-run failed jobs** to keep the same build number.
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

### Option B — Archive and upload in Xcode on your Mac

1. In Terminal on the Mac, in the repository folder:
   ```bash
   git checkout main
   git pull
   xcodegen generate
   open FTCTeamHub.xcodeproj
   ```
   If `xcodegen` is missing, run `brew install xcodegen` first. The project is generated from `project.yml`, which is pinned to version `2.0`, build `16`.
2. In **Xcode → Settings → Apple Accounts** (named **Accounts** in older Xcode versions), confirm the paid Apple Developer Apple ID for team `63A8R325TS` is signed in with the Account Holder or Admin role so Xcode can create distribution signing assets.
3. Select the **FTCTeamHub** scheme and **Any iOS Device (arm64)** as the run destination.
4. Open target **FTCTeamHub** → **Signing & Capabilities**: check **Automatically manage signing**, choose the paid team, and confirm bundle ID `com.wildcircuits36611.teamhub` and **Sign in with Apple** in the capability list. Target **General** must show Version `2.0` and Build `16`.
5. Choose **Product → Archive**. If Xcode asks to trust the pinned MLX package plugin, choose **Trust & Enable**.
6. In the Organizer, select the new archive → **Distribute App** → **App Store Connect** → **Distribute** (Xcode 26 may show **TestFlight & App Store** or **App Store Connect** with an **Upload** option). Keep **Upload your app's symbols** checked. Leave **Manage version and build number** off, or confirm the version stays `2.0` and the build stays `16`; if Xcode changes the build number, stop and re-archive. Choose **Automatically manage signing** and the same team. Xcode creates or downloads the Apple Distribution certificate and App Store provisioning profile. Click **Upload**.
7. Wait for "Upload succeeded". App Store Connect processes build **2.0 (16)** for TestFlight in about 10–30 minutes.

If **Product → Archive** fails with `Your team has no devices from which to generate a provisioning profile`, Xcode is trying to create a development profile and the team has no registered device. Connect an iPhone or iPad to the Mac with a cable, trust the Mac, select the device as the run destination and click **Run** once so Xcode registers it. Then select **Any iOS Device (arm64)** and archive again. If you cannot register a device, use Option A, or sign manually for distribution: in the Apple Developer portal create or download an **Apple Distribution** certificate and an **App Store** provisioning profile for `com.wildcircuits36611.teamhub`; in **Signing & Capabilities** turn off **Automatically manage signing**, choose that certificate and profile, then archive again.

The `main` project already contains the live public `Resources/GoogleService-Info.plist`, so no Firebase download is needed. Do not commit the generated `FTCTeamHub.xcodeproj` or local signing changes.

## 6. Test with TestFlight — You

### What to check in TestFlight

1. **Build status:** App Store Connect → **TestFlight** → **iOS** shows **2.0 (16)** after processing (about 10–30 minutes after upload) with status **Ready to Submit** or **Ready for Testing**. If it says **Missing Compliance**, open the build and answer the export-compliance question: the app uses only exempt encryption (`Info.plist` sets `ITSAppUsesNonExemptEncryption` to `false`).
2. **Test information:** click **What to Test** and note the focus: security-pass retest (roles, finance access, tasks, notes, checklist sign-off, revoke and re-invite, account deletion).
3. **Tester access:** add your Apple ID to an **Internal Testing** group (internal testers do not need Beta App Review) and enable build 2.0 (16) for the group.
4. **Install:** on the iPhone and the iPad (iOS/iPadOS 17 or later), open TestFlight → **FTC Workspace** → **Install** build **2.0 (16)**. If the older build is still installed, let TestFlight update it or uninstall the old app first.
5. **Version check and source check:** in the app, open **Settings → About Team Hub** and confirm version **2.0** and build **16**. If it shows an older number, uninstall the app and install it from TestFlight again. Confirm the upload came from the `main` commit you pulled: for Option A, `commit.txt` in the `FTCTeamHub-app-store-6` artifact equals `git rev-parse main`; for Option B, `git rev-parse HEAD` on the Mac after `git pull` matched the archived checkout.
6. **Flow checks:** test these flows and record any failure. Focus on the flows changed since build 13: first-launch Agree gate, Create Account name and agreement checkbox, in-app Privacy Policy and Terms of Use, Mail to ftc36611@gmail.com, Mentor and Coach roles, single-line role picker, invite link card, parts catalog, task and note saving, checklist sign-off lock, practice readiness, member revoke and re-invite, and finance access by role.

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

Follow [`app-store-connect-listing.md`](app-store-connect-listing.md) for the exact App Privacy answers, age rating, pricing, availability, App Review Information (one sign-in pair, with the second account in Notes) and the two review demo accounts; its section 8 has the final order. Use [`app-store-listing.md`](app-store-listing.md) for the name, subtitle, promotional text, description, keywords, URLs, category and copyright. Use section 3 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md) for the App Privacy tables and [`review-notes.md`](review-notes.md) for App Review notes.

### Screenshots

Workflow run [`51435711687`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51435711687) on commit `c3f9b09` (Xcode 26.6, iOS 26.5) ran `UITests/AppStoreScreenshotTests.swift` on iPhone 17 Pro Max (6.9-inch), iPhone 17 Pro (6.3-inch Dynamic Island medium) and iPad Pro 13-inch (M5), set the simulator clock to 9:41, and exported ten captures per device: the eight earlier screens plus `09-sign-in-legal-light` (sign-in with the legal consent footer) and `10-settings-about-light` (Settings Legal & Support and About credit); `02-match-day-brief-dark` and `08-team-access-light` were refreshed. The iPhone job passed on attempt 2 (285.933 s), the medium iPhone job passed on attempt 4 (288.654 s), and the iPad job passed on attempt 5 (177.074 s); earlier queued jobs were cancelled after 15 minutes in the GitHub macOS runner queue. All 30 PNGs were reviewed before commit; details are in [`screenshots/README.md`](screenshots/README.md). The files live in:

- `docs/app-store/screenshots/iphone/` — iPhone 17 Pro Max: 1320 × 2868 pixels (10 files)
- `docs/app-store/screenshots/iphone-medium/` — iPhone 17 Pro: 1206 × 2622 pixels (10 files)
- `docs/app-store/screenshots/ipad/` — iPad Pro 13-inch (M5): 2064 × 2752 pixels (10 files)

Upload the ten images of each set in filename order to the matching slots in App Store Connect. Apple's current screenshot specifications list the iPhone Dynamic Island **medium** display and the iPad **13-inch** display as required, so the 6.3-inch and iPad sets are the mandatory ones; the 6.9-inch large set is an optional additional set that showcases the largest screen. Review the current images again before upload and re-run the workflow after any UI change.

The captures use the labeled fixture workspace (`--ui-testing-workspace`, `--ui-testing-membership`) and contain no real student data. They show the real app UI in the simulator, not a signed build. Run **App Store screenshots** again after any UI change and replace the files.

### App Privacy, rating and pricing

- **App Privacy:** follow section 3 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md), checked on 2026-12-24 against every `PrivacyInfo.xcprivacy` in the signed 2.0 (15) IPA. Select **12 data types**: 11 linked to the user (Name, Email Address, Phone Number, Other Financial Info, Coarse Location, Emails or Text Messages, Other User Content, User ID, Device ID, Other Usage Data, Other Data Types) and 1 not linked (Other Diagnostic Data). Purposes and sources are in the guide's Table A and Table B. **No data is used for tracking.** No ads, analytics or crash-reporting SDKs. Film and Local Assistant processing stays on device.
- **Age rating:** answer the current questionnaire exactly as in [`app-store-connect-listing.md`](app-store-connect-listing.md) section 3: select only **User-Generated Content** and **Messaging and Chat**; Social Media, Unrestricted Web Access, Shared Location, Advertising and the rest are **No**; Profanity or Crude Humor is **Infrequent**; every other content section is **None**. The calculated rating is **9+**; choose **Override to Higher Age Rating → 13+** because the Terms of Use require users to be 13 or older. Do not choose Made for Kids or the Kids Category.
- **Pricing:** Free; keep the default tax category **App Store software**; no in-app purchases; no ads.
- **Category:** Primary Productivity; Secondary Education is optional.
- **Availability:** **All Countries or Regions** (175), **Public** distribution, iPhone and iPad, Apple silicon Mac on; turn Apple Vision Pro off by deselecting **Make this app available on Apple Vision Pro** under **Apple Vision Pro Availability** and saving (compatible iPhone and iPad apps are listed on Vision Pro by default); release option **Manually release this version**.

### Review demo accounts

App Review needs two working email/password accounts and a seeded workspace. The repository does not contain them and must not contain them. The full walkthrough with exact app labels and sample records is [`app-store-connect-listing.md`](app-store-connect-listing.md) section 7.

1. Create the **administrator** account in the signed TestFlight build 2.0 (16) with a Gmail `+` alias (for example `yourname+reviewadmin@gmail.com`), verify the email link, then **Create a Team** (`Wild Circuits Reviewer Demo`, team number `36611`, unique lowercase workspace code).
2. Seed sample records through the app: task, notebook entry, inventory part, robot issue, meeting, budget category and one expense, and a Team Chat message (scouting report optional).
3. Invite the second account with the **Viewer** role (Hub → Invite a Teammate). Sign out, create the **Viewer** account with the second alias, verify it, then Join a Team with the workspace code. Confirm the restricted-finance view.
4. Enter in App Store Connect → **App Review Information**: Sign-in required **Yes**; User name and Password = the **administrator** account; **Notes** = the section 4 block with the Viewer account and workspace code filled in, under **4,000 bytes**; contact name, monitored email and phone number. Keep both accounts and the workspace active until review finishes.
5. Do not put the credentials in this repository, screenshots, commit messages or public issues.

## 8. Submit for review — You

Follow the exact order and values in [`app-store-connect-listing.md`](app-store-connect-listing.md) section 8.

1. In App Store Connect, open version **2.0**.
2. Select the processed build **2.0 (16)** from TestFlight.
3. Complete **App Privacy**, **Age Rating**, **Pricing**, **Availability** and **App Review Information**.
4. Choose **Manually release this version** so you control the release date after approval.
5. Click **Add for Review**, then **Submit to App Review**.
6. After approval, release the version manually.

## Remaining repository-side hardening (not required for first review)

- Enable Firebase App Check for production before public launch.
- Run Xcode **Generate Privacy Report** from the signed archive and compare bundled SDK manifests with the App Privacy answers.
- After the first live account tests, record the evidence in [`README.md`](README.md) and [`../release.md`](../release.md).
