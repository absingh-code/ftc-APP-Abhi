# App Store Submission Runbook — Team Hub 2.0

**Prepared:** 2026-12-23
**App:** Team Hub, version 2.0 (11), bundle ID `com.wildcircuits36611.teamhub`
**Backend:** Firebase project `wild-circuits-team-hub` (live)
**Repository:** [github.com/absingh-code/ftc-APP-Abhi](https://github.com/absingh-code/ftc-APP-Abhi)

This runbook is the shortest path from the current repository to a Team Hub build in TestFlight and a submitted App Store version. Steps marked **You** need your Apple Developer account or App Store Connect access. Steps marked **Actions** run in GitHub Actions.

## Current status

| Area | Status | Evidence |
|---|---|---|
| App source, unit tests, UI smoke tests, emulator rules | Done | CI run `51397533743` on `5d0cfc9` (attempt 5): `simulator` passed the unit bundle (including the content safety test) and UI smoke tests, `firebase` passed 176/176 emulator tests, and `film-ipa` passed the Xcode 27 device build. The `ipa` job was cancelled in the GitHub macOS queue before it started. Use the signed workflow in step 5 for the release build. |
| Live backend | Done | `wild-circuits-team-hub` has Email/Password and Google providers, Firestore rules and index override deployed. Apple provider still needs setup. |
| Privacy manifest and export-compliance key | Done | `Resources/PrivacyInfo.xcprivacy` and `ITSAppUsesNonExemptEncryption = false` in `Resources/Info.plist`. |
| Signed release pipeline | Added, not yet run with Apple credentials | `.github/workflows/app-store.yml` and `scripts/build-app-store-ipa.sh`. Only `FTCTEAMHUB_FIREBASE_PLIST_BASE64` is set in GitHub; the four Apple secrets in step 3 are still missing. |
| 6.9-inch iPhone, 6.3-inch iPhone and 13-inch iPad screenshots | Done and reviewed; upload in App Store Connect | Workflow run `51369198643` on commit `69a2e42` (iPhone 17 Pro Max, iPhone 17 Pro, iPad Pro 13-inch (M5); iOS 26.5, Xcode 26.6; 8 PNGs per set) in `docs/app-store/screenshots/`; provenance in [`screenshots/README.md`](screenshots/README.md). |
| Paid Apple Developer Program membership | **Active** | You have a paid Apple Developer account. Copy the Team ID from Membership Details and create the four GitHub secrets in step 3. |
| App Store Connect app record, TestFlight and App Review | **Not done** | Needs the paid membership and the steps below. |
| Physical-device and live-account testing | **Not done** | Needs a signed TestFlight build. |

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
| Platform | iOS |
| App name | `Team Hub: FTC Workspace` (if taken, use `Team Hub: Robotics Workspace`) |
| Primary language | English (U.S.) |
| Bundle ID | `com.wildcircuits36611.teamhub` (if it is not listed, create the App ID first in step 4) |
| SKU | `wildcircuits-teamhub-2` (or another unique internal value) |
| User access | Full Access |

The app record must exist before the first upload from GitHub Actions. App Store Connect cannot create the record through the App Store Connect API.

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

The existing secret `FTCTEAMHUB_FIREBASE_PLIST_BASE64` is already set in GitHub and is optional. The tracked live Firebase client plist in `Resources/` is used when that secret is absent. The four Apple secrets must be added by you, the Apple account owner, because they come from your Apple login and two-factor authentication. Do not paste the `.p8` private key into chat, issues or commits. After you add all four secrets, you can trigger **App Store signed release** yourself or ask for it to be triggered and checked.

Never commit a `.p8`, `.p12`, `.mobileprovision` or service-account file. `python3 scripts/static-audit.py` rejects them.

## 4. Enable Sign in with Apple — You

Sign in with Apple is required because the app also offers Google sign-in. The source code and entitlements are already present; the Apple App ID and Firebase provider must be enabled.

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

No Firestore rule or index deployment is needed for this step; the current rules are already deployed on `wild-circuits-team-hub`.

## 5. Build and upload the signed build — Actions

You do not need to open Xcode first. The signed workflow builds, verifies and uploads the app from GitHub. Open Xcode only if you want to test locally on a Mac or run **Generate Privacy Report**.

1. Open GitHub → **Actions** → **App Store signed release** → **Run workflow**.
2. Keep **Upload the signed build to App Store Connect / TestFlight** checked.
3. Leave **build number** blank. The workflow uses `10 + run number`, so every upload gets a unique build number. You can type a number to override it.
4. Start the workflow and wait 30–60 minutes.

The workflow:

- validates the four Apple secrets;
- writes the API key to a temporary folder and removes it at the end;
- archives `FTCTeamHub` with automatic cloud signing and the `app-store-connect` export method;
- verifies the signature, Apple Distribution authority, Team ID, bundle ID, Sign in with Apple entitlement, embedded privacy manifest and Firebase configuration;
- runs `scripts/verify-ipa.py --signed`;
- uploads the archive to App Store Connect;
- stores the signed IPA, logs, `sha256.txt`, `commit.txt` and `release.txt` as the artifact `FTCTeamHub-app-store-<run number>`.

To test signed export without uploading, run the workflow with **Upload** unchecked. To test the pipeline before the app record exists, leave **Upload** unchecked.

If the run fails:

| Failure | Fix |
|---|---|
| Missing secrets | Add all four secrets in step 3. |
| Cloud signing permission error | Confirm the API key is a **Team Key** with the **Admin** role. Delete and recreate the key if it is an Individual key or has a lower role. |
| No suitable application records were found | Create the App Store Connect app record in step 2 with the exact bundle ID. |
| Entitlement or capability error | Finish step 4, then run the workflow again. Xcode regenerates the profile from the App ID. |

## 6. Test with TestFlight — You

1. In App Store Connect → **TestFlight**, wait for the build to finish processing.
2. If App Store Connect asks about encryption, confirm that the app uses only exempt encryption. `Info.plist` already sets `ITSAppUsesNonExemptEncryption` to `false`.
3. Add your Apple ID as an internal tester. Install Team Hub from TestFlight on an iPhone and an iPad running iOS/iPadOS 17 or later.
4. Test these flows and record any failure:

| Area | Checks |
|---|---|
| Sign-in | Sign in with Apple (including private relay if available), Google, and email/password; email verification and password reset |
| Teams | Create a team, invite member/scout/viewer, join with the workspace code, promote a member, revoke access |
| Roles and finance | Coordinator sees Operations and finance; member/scout/viewer cannot open finance records |
| Offline | Reopen cached non-finance data offline; confirm coordinator workspaces require an online role check |
| Moderation | Report a chat message, block and unblock a teammate, remove a reported message as a coordinator |
| Account deletion | Delete a member account; delete a sole administrator account after handoff; confirm the Apple revocation path |
| Device features | QR scanner, film import/playback, optional local assistant; large text and VoiceOver; iPad layout |
| Notifications/links | Open an invite link (`ftcteamhub://join?code=...`), share an invitation, copy the workspace code |

`docs/app-store/README.md`, [`../signed-build.md`](../signed-build.md) and [`../account-lifecycle.md`](../account-lifecycle.md) have the full checklist.

## 7. Fill in the App Store listing — You

Use [`app-store-listing.md`](app-store-listing.md) for the name, subtitle, promotional text, description, keywords, URLs, category and copyright. Use the **App Privacy answers** table in [`README.md`](README.md). Use [`review-notes.md`](review-notes.md) for App Review notes.

### Screenshots

Workflow run [`51369198643`](https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51369198643) on commit `69a2e42` (Xcode 26.6, iOS 26.5) ran `UITests/AppStoreScreenshotTests.swift` on iPhone 17 Pro Max (6.9-inch), iPhone 17 Pro (6.3-inch Dynamic Island medium) and iPad Pro 13-inch (M5), set the simulator clock to 9:41, and exported eight captures per device. The iPad job was cancelled while queued on attempt 1 (GitHub macOS capacity) and passed on attempt 2. All 24 PNGs were reviewed before commit; details are in [`screenshots/README.md`](screenshots/README.md). The files live in:

- `docs/app-store/screenshots/iphone/` — iPhone 17 Pro Max: 1320 × 2868 pixels (8 files)
- `docs/app-store/screenshots/iphone-medium/` — iPhone 17 Pro: 1206 × 2622 pixels (8 files)
- `docs/app-store/screenshots/ipad/` — iPad Pro 13-inch (M5): 2064 × 2752 pixels (8 files)

Upload the eight images of each set in filename order to the matching slots in App Store Connect. Apple's current screenshot specifications list the iPhone Dynamic Island **medium** display and the iPad **13-inch** display as required, so the 6.3-inch and iPad sets are the mandatory ones; the 6.9-inch large set is an optional additional set that showcases the largest screen. Review the current images again before upload and re-run the workflow after any UI change.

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
