# Signed iPhone build

This is the build guide for the current working tree (Team Hub 2.0, build 16). The shared backend is live on `wild-circuits-team-hub`. CI run `50586177643` (commit `bac18cc`) passes all four jobs and builds a verified unsigned 2.0 (11) archive with 20 unit + 2 native integration + 10 UI smoke tests and 176/176 emulator tests passing. The December 21 overhaul (commit `b8b7781`) adds 15 direct `createTeam`/`acceptInvite` tests (35 unit tests total), the `HubMark` vector logo and app icon, and the rebuilt design system and flows; CI run `50932046680` on commit `19e5d12` passes all four jobs with 38 unit-bundle tests (21 general + 2 native integration + 15 direct onboarding), 13 UI smoke tests, 176/176 emulator tests and both unsigned 2.0 (11) IPAs built. A signed build still needs a paid Apple Developer team and the Sign in with Apple capability. The delivered `1.5 (10)` IPAs predate Sign in with Apple and in-app account deletion and remain unsigned. The December 23 pass (commit `07595fb`, CI run `51236013009`) adds the obsidian splash with a code-drawn frosted orb, slim `HubMark`, new palettes and monochrome Obsidian default, and passes all four jobs with 38 unit-bundle tests, 14 UI smoke tests and 176/176 emulator tests.

## Verified project configuration

| Item | Current value | Status |
|---|---|---|
| Bundle ID | `com.wildcircuits36611.teamhub` | Matches `project.yml`, the Firebase validation script, and the release archives. Keep it. |
| Device entitlements | `scripts/Device.entitlements` | Contains `com.apple.developer.applesignin` with `Default`. |
| Simulator entitlements | `scripts/Simulator.entitlements` | Contains the same Apple entitlement for simulator builds; not used for a device archive. |
| Signing style | `CODE_SIGN_STYLE: Automatic` in `project.yml` | Xcode can create/update the development or Ad Hoc profile after you select a team. |
| Xcode project | Generated from `project.yml` | There is no checked-in `.xcodeproj`; run `xcodegen generate`. `SystemCapabilities` declares Sign in with Apple so the capability survives regeneration. |
| Firebase configuration | `Resources/GoogleService-Info.plist` | **Tracked** public client config for the live `wild-circuits-team-hub` project. Local builds work with no Firebase setup. CI can override it with the `FTCTEAMHUB_FIREBASE_PLIST_BASE64` GitHub Actions secret. |
| Apple capability | App ID + provisioning profile | **Must be enabled in the Apple Developer portal**; the source entitlement alone is not enough. |
| Apple Developer Program | Paid membership | Required for Sign in with Apple and for an installable Ad Hoc/App Store export. A free Personal Team cannot sign this capability. |
| Export options | `scripts/ExportOptions.release-testing.plist.example` | Template; copy it, replace the team ID, and keep it out of git. |

The Firebase plist is a public client configuration and is committed; Apple signing certificates, profiles and keys are never committed. The shared project `wild-circuits-team-hub` was provisioned on 2026-12-17 and smoke-tested through public REST APIs: an unauthenticated read was denied; a new verified email/password account created a workspace, admin member and membership index, posted a chat message, read the workspace and chat query back; the test documents and account were then deleted. Interactive Google/Apple sign-in and signed-in device flows were not tested.

## What Windows can and cannot do

| Task | Windows | Requirement |
|---|---|---|
| Edit the Swift source, rules, docs | Yes | This checkout |
| Run the Firebase emulator/tests | Yes | Node 22, Java 21, pnpm |
| Verify an existing IPA's hashes/contents | Yes | Python scripts in this repo |
| `xcodegen generate` | Not practically | macOS with XcodeGen |
| `xcodebuild archive` / sign / export an IPA | No | macOS with Xcode and the iOS SDK |
| Test Sign in with Apple on a device | No | A signed build on a registered iPhone |

Xcode is macOS-only. A Windows PC can prepare files and verify a delivered IPA, but it cannot compile this app or create a signed IPA. Use a Mac (Apple silicon recommended for the pinned MLX packages), a cloud Mac, or a macOS CI runner. Sideloadly/AltStore can re-sign an existing IPA on Windows, but that is not an Xcode build: the IPA must already contain the app, and the profile must include the Sign in with Apple capability and the target device. Re-signing the delivered `1.5 (10)` IPA cannot add Sign in with Apple or the newer account-deletion code; only a new archive from this source can. A free Apple ID cannot sign the Apple capability.

## Prerequisites

1. **Paid Apple Developer Program membership** for the team that owns the App ID. Sign in with Apple is a paid-program capability; a free Personal Team cannot produce a build with it.
2. A Mac with **Xcode 26.6 or newer** (Xcode 27.1 for the iOS 27 film-review path). Install the iOS platform and accept the Xcode license.
3. **XcodeGen**:
   ```bash
   brew install xcodegen
   ```
4. An iPhone/iPad running iOS 17 or later, with its UDID registered in the developer account for Ad Hoc distribution. For Development export, Xcode can register a connected device.
5. A signing identity already present in the login keychain for the command-line script. Open the project in Xcode first, select the team, and run once on a connected device (or create an Apple Development certificate in the developer portal). Automatic signing can create/update a provisioning profile, but the script deliberately refuses to start with no signing identity.
6. The **Firebase iOS app** registered for exactly `com.wildcircuits36611.teamhub`.
7. A **Firebase project owner/admin** role to enable the Apple provider and deploy Firestore rules.

## 1. Firebase configuration

The shared 2.0 backend is the Firebase project `wild-circuits-team-hub` (project number `879622790480`): iOS app `Team Hub`, Email/Password and Google providers enabled, Firestore Native in `nam5`, rules and the `records.data` index override deployed.

**No setup is needed.** `Resources/GoogleService-Info.plist` and the matching Google callback scheme in `Resources/Info.plist` are tracked in this repository. They contain public Firebase client identifiers, not private keys. The live backend accepts new accounts, and any verified account can create its own team workspace in the app.

CI may override the file with the `FTCTEAMHUB_FIREBASE_PLIST_BASE64` GitHub Actions secret, which is set for this repository. `scripts/configure-firebase.py` validates the plist and refreshes the callback scheme. The signed/unsigned build scripts restore both `Info.plist` and `GoogleService-Info.plist` after they finish.

For a custom Firebase project:

1. Open that project in the Firebase console and select or add the iOS app with bundle ID `com.wildcircuits36611.teamhub`.
2. Download `GoogleService-Info.plist` and replace `Resources/GoogleService-Info.plist`.
3. Run `python3 scripts/configure-firebase.py` so the matching Google callback scheme is written to `Info.plist`, then commit both files.
4. Deploy the rules and indexes from the repository root with `firebase deploy --only firestore:rules,firestore:indexes`.

## 2. Configure the App ID and Apple capability

In [Apple Developer → Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources/identifiers/list):

1. Select the App ID `com.wildcircuits36611.teamhub` (create an explicit App ID if it does not exist).
2. Enable **Sign in with Apple**. Click **Configure** and make this App ID the primary App ID. Save.
3. Ensure the capability change is reflected in the provisioning profile. With automatic signing, Xcode regenerates it after you select the team. With manual signing, create/download a new profile.
4. If you want Firebase to revoke Apple tokens on account deletion, also configure the **Services ID** and **key**:
   - Create a Services ID (for example `com.wildcircuits36611.teamhub.web`).
   - Enable Sign in with Apple for it and associate the primary App ID above.
   - Add the return URL:
     ```
     https://<YOUR_FIREBASE_PROJECT_ID>.firebaseapp.com/__/auth/handler
     ```
     For the shared 2.0 project this is `wild-circuits-team-hub`, so the URL is `https://wild-circuits-team-hub.firebaseapp.com/__/auth/handler`. Confirm your own project ID in the Firebase console.
   - Create a **Sign in with Apple private key** (`.p8`) and record its Key ID. Do not put the `.p8` file in this repository.
5. Note the 10-character **Team ID** from the Apple Developer account membership page.

## 3. Enable Apple in Firebase Authentication

Firebase console → **Authentication → Sign-in method → Apple**:

- Enable the provider.
- For native iOS sign-in, the Service ID/Team ID/Key ID/private-key fields can be left empty only if you do not need server-side token revocation. This app does call `revokeToken(withAuthorizationCode:)` during account deletion.
- To make revocation work, fill in:
  - Service ID (the Services ID from step 2)
  - Apple Team ID
  - Key ID
  - The private key contents (paste into the Firebase console; never commit it)
- Save.

If revocation is not configured, Apple sign-in can still work, but deletion will show the app's manual-removal instructions instead of revoking automatically.

The rules and index configuration are already deployed to `wild-circuits-team-hub`; redeploy them after any change or to a custom project:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

The administrator invite-list query requires the updated rules. Chat orders only by `createdAt`, which uses Firestore's automatic single-field index; `firestore.indexes.json` has no composite indexes and only disables indexing on `records.data`.

## 4. Create the provisioning assets

### Automatic signing (recommended)

Xcode → target **FTCTeamHub** → **Signing & Capabilities**:

- Check **Automatically manage signing**.
- Team: select the paid team.
- Bundle Identifier: `com.wildcircuits36611.teamhub`.
- Confirm **Sign in with Apple** appears in the capability list. The target uses `scripts/Device.entitlements` for device builds; the entitlement must also be present in the generated profile.
- Add a connected iPhone as the run destination once to register it if you will use Development export.

Xcode creates a development profile and certificate. For Ad Hoc, create an **Ad Hoc** profile in the developer portal that selects the same App ID, a distribution certificate, and the registered device UDIDs. Xcode can also manage this when you choose **Release Testing** in the export dialog.

### Manual signing (alternative)

Create or download:

- An Apple Development certificate for a Development install, or an Apple Distribution certificate for Ad Hoc.
- A Development or Ad Hoc provisioning profile for the explicit App ID, including the Sign in with Apple capability and the device UDIDs.
- Install the certificate/profile in the login keychain, then choose the team/profile under Signing & Capabilities.

Check the keychain:

```bash
security find-identity -v -p codesigning
```

## 5. Generate and archive

From the repository root:

```bash
python3 scripts/configure-firebase.py
xcodegen generate
open FTCTeamHub.xcodeproj
```

In Xcode:

1. Select the **FTCTeamHub** scheme and target.
2. Confirm **Signing & Capabilities** shows the correct Team, the exact bundle ID, and **Sign in with Apple**.
3. Set the run destination to **Any iOS Device (arm64)**. Do not archive a simulator destination.
4. If Xcode asks you to trust the pinned MLX package plugin, choose **Trust & Enable**. The scripted path passes `-skipPackagePluginValidation` for the same reviewed dependencies.
5. **Product → Archive**.
6. In the Organizer, select the new archive and click **Distribute App**.
7. Choose:
   - **Release Testing** for an Ad Hoc IPA for registered devices, or
   - **Debugging** for a Development-signed IPA for your own registered devices.
8. Choose automatic signing and the correct team, or select the matching profile. Review the entitlements and export.
9. Save the exported folder. It contains `FTCTeamHub.ipa` and an `ExportOptions.plist`.

For a device you will hand to someone else, use Ad Hoc and make sure their UDID is in the profile. For your own connected device, Development/Debugging is sufficient.

### Archive and upload to App Store Connect in Xcode

`main` is pinned to `2.0 (16)`, so a Release archive from `main` in Xcode is build **16**. The next **App Store signed release** workflow run (run 6) also builds `2.0 (16)`. Use one path only: App Store Connect rejects a second upload with the same build number.

1. On the Mac, in the repository folder:
   ```bash
   git checkout main
   git pull
   xcodegen generate
   open FTCTeamHub.xcodeproj
   ```
2. Select the **FTCTeamHub** scheme and **Any iOS Device (arm64)** as the run destination.
3. Target **FTCTeamHub** → **Signing & Capabilities**: keep **Automatically manage signing**, select the paid team (Team ID `63A8R325TS`), and confirm the bundle ID `com.wildcircuits36611.teamhub` and **Sign in with Apple**. If the team is not listed, add the paid Apple ID in **Xcode → Settings → Accounts**. Target **General** must show Version `2.0` and Build `16`.
4. Choose **Product → Archive**. If Xcode asks to trust the pinned MLX package plugin, choose **Trust & Enable**.
5. In the Organizer, select the new archive → **Distribute App** → **App Store Connect** → **Upload** → **Next**. Keep **Upload your app's symbols** checked. On the signing screen choose **Automatically manage signing** and the same team. Xcode downloads or creates the Apple Distribution certificate and App Store provisioning profile. Click **Upload**.
6. Wait for "Upload succeeded". App Store Connect processes build **2.0 (16)** for TestFlight in about 10–30 minutes.

If **Product → Archive** fails with `Your team has no devices from which to generate a provisioning profile`, Xcode has no registered device for a development profile. Connect an iPhone or iPad to the Mac with a cable, trust the Mac, select the device as the run destination and click **Run** once. Xcode registers the device. Then select **Any iOS Device (arm64)** and archive again. Another option is the App Store signed release workflow in section 6b: it cloud-signs the IPA, needs no device, and its next run (run 6) builds 2.0 (16).

## 6. Scripted archive/export

The repository also includes `scripts/build-signed-ipa.sh` for an authorized Mac. **Commit all source changes first, including untracked files**: the script refuses a dirty tree so `commit.txt` identifies exactly the source that produced the archive. If you intentionally want a temporary build without committing, use `git stash -u` and restore it afterward; do not stash the new Apple/deletion source if that is what you are testing.

```bash
git status --porcelain   # must print nothing before the signed build
cp scripts/ExportOptions.release-testing.plist.example scripts/ExportOptions.plist
# Edit scripts/ExportOptions.plist and replace ABCDE12345 with the real 10-character team ID.
export FTCTEAMHUB_APPLE_TEAM_ID=ABCDE12345
export FTCTEAMHUB_EXPORT_OPTIONS_PLIST="$PWD/scripts/ExportOptions.plist"
bash scripts/build-signed-ipa.sh
```

The template uses the current `release-testing` export method (Ad Hoc, registered devices). For a Development export, change it to `debugging` and use a development certificate/profile.

The script:

- Requires a valid 10-character team ID, an absolute export options path, a matching `teamID`, `destination = export`, a clean tree, and a keychain signing identity.
- Validates the Firebase plist and regenerates the Xcode project. `project.yml` declares the Sign in with Apple capability, so regeneration does not drop it.
- Archives and exports one IPA.
- Verifies the archive, signature, team identifier, bundle ID, embedded Firebase plist, and `com.apple.developer.applesignin` entitlement.
- Restores `Resources/Info.plist` after the run.

Output is under `build/signed/<timestamp>/export/`, with the archive, logs, and SHA-256 alongside it.

## 6b. App Store signed release from GitHub Actions

You do not need a Mac for the App Store path. `.github/workflows/app-store.yml` (**App Store signed release**) uses Xcode cloud signing with an App Store Connect **Team Key** that has the **Admin** role. Follow [`app-store/submission-runbook.md`](app-store/submission-runbook.md) to create the app record, the API key and the four repository secrets.

1. In GitHub → **Actions** → **App Store signed release** → **Run workflow**, leave **Upload** checked for TestFlight, or uncheck it for a signed build that is only verified and stored as an artifact.
2. Leave **build number** blank to use `10 + run number` (the next run, run 6, builds `2.0 (16)`, which matches `project.yml`), or type a unique build number.
3. The workflow prepares the `.p8` key in a temporary folder, archives `FTCTeamHub` unsigned, ad-hoc signs the embedded frameworks and the app with `scripts/Device.entitlements` so Sign in with Apple survives export, cloud-signs the App Store IPA at `xcodebuild -exportArchive` with the `app-store-connect` export method and `Apple Distribution`, verifies the exported IPA (signature, nested framework signatures, Team ID, Sign in with Apple entitlement, provisioning profile) with `codesign` and `verify-ipa.py --signed`, uploads with `destination = upload`, and deletes the key at the end. The archive step must stay unsigned: XcodeGen writes `CODE_SIGN_IDENTITY = iPhone Developer` for the iOS app target, so a signed archive on a fresh runner asks Apple for an iOS App Development profile and a registered device.
4. Download the `FTCTeamHub-app-store-<run number>` artifact to inspect the signed IPA, `sha256.txt`, `commit.txt`, `release.txt`, `codesign` output and logs.

**Verified on 2026-12-24:** run `51501641803` (run 3, build 13, commit `7323020`) passed every step and uploaded `FTCTeamHub-2.0-13-app-store.ipa` to App Store Connect (artifact `FTCTeamHub-app-store-3`; 31,292,015 bytes; SHA-256 `6ee88559fca23c6f22a91daee6d225f0b842c22e410e9f698107b26921599349`; `verify-ipa.py --signed` PASS). The first run (`51493182234`) failed in the archive on a development-profile request. The second (`51498210424`, build 12) exported a valid signed IPA but stopped at the authority check because `codesign -dv` prints no `Authority=` lines on macOS 26.6; `7323020` uses `codesign -dvv`. The upload log warns that the archive has no dSYMs for five frameworks (FirebaseFirestoreInternal, absl, grpc, grpcpp, openssl_grpc) and that uploads need the iOS 27 SDK from April 2027; neither blocks the upload.

The local scripted path above (`scripts/build-signed-ipa.sh` with `release-testing`) still builds an Ad Hoc IPA for registered devices. The App Store workflow does not replace physical-device testing: install the TestFlight build and run the matrix below before submission.

## 7. Install and verify

Install the IPA with Apple Configurator, Xcode's Devices and Simulators window, or your MDM. For an Ad Hoc build, the profile must include the device UDID. On the iPhone, trust the developer certificate if prompted (**Settings → General → VPN & Device Management**).

Verify the signed package on the Mac:

```bash
unzip -tq FTCTeamHub.ipa
unzip -q FTCTeamHub.ipa -d /tmp/teamhub-signed
codesign --verify --deep --strict /tmp/teamhub-signed/Payload/FTCTeamHub.app
codesign -dv /tmp/teamhub-signed/Payload/FTCTeamHub.app
codesign -dvv /tmp/teamhub-signed/Payload/FTCTeamHub.app  # prints the Authority chain (use this on macOS 26.6)
codesign -d --entitlements :- /tmp/teamhub-signed/Payload/FTCTeamHub.app
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' /tmp/teamhub-signed/Payload/FTCTeamHub.app/Info.plist
```

The entitlement output must contain `com.apple.developer.applesignin`, and the bundle ID must be `com.wildcircuits36611.teamhub`.

## 8. Live test before calling it ready

1. Launch on a physical device with a clean install.
2. Sign in with Apple on the first authorization (test both a shared and a private-relay email).
3. Sign out and sign in again; Apple does not return the name on the second authorization, so the existing profile name must remain.
4. Create/join a team and verify Firestore rules accept the account.
5. Test account deletion as:
   - a sole administrator with an eligible successor;
   - a sole administrator with only a non-promotable role (must be blocked with the roster-repair message);
   - a sole member;
   - a non-administrator.
6. Verify the Apple token revocation path if configured; then verify the manual-removal notice by temporarily disabling the Apple OAuth configuration.
7. Delete and reinstall to confirm local cleanup, then sign in as another account and confirm no old workspace data appears.
8. Run the live account matrix in [`account-lifecycle.md`](account-lifecycle.md).

## Common signing failures

| Error | Fix |
|---|---|
| `Sign in with Apple` unavailable / entitlement missing | Enable the capability on the App ID, regenerate the profile, and confirm the device target uses `scripts/Device.entitlements`. |
| `Your team has no devices from which to generate a provisioning profile` / `No profiles ... iOS App Development provisioning profiles` | Xcode tried to sign with a development profile. App Store distribution profiles do not need devices; archive unsigned, ad-hoc sign the device entitlements, and sign at export as `scripts/build-app-store-ipa.sh` does. |
| `Provisioning profile doesn't include the com.apple.developer.applesignin entitlement` | The App ID or profile was created before the capability. Recreate/regenerate the profile after enabling it. |
| `No signing certificate ... found` | Add the correct Apple Development/Distribution certificate to the login keychain, or enable automatic signing. Run a development install once in Xcode before using the script. |
| Xcode asks to trust a package plugin | Choose **Trust & Enable** for the pinned MLX plugin; the script uses `-skipPackagePluginValidation` for the reviewed dependency graph. |
| `Authority=...` missing from `codesign -dv` output | On macOS 26.6 `-dv` prints only a short summary. Use `codesign -dvv` to print the certificate chain, as `scripts/build-app-store-ipa.sh` does. |
| `Firebase configuration ... absent` / app shows config notice | Add `Resources/GoogleService-Info.plist` for the exact bundle ID. |
| `The bundle ID does not match` / Google sign-in fails | Keep `com.wildcircuits36611.teamhub`; a different bundle ID needs a new Firebase iOS app, plist, and OAuth client. |
| Ad Hoc IPA will not install | The device UDID is not in the profile, or the export used App Store/development instead of Release Testing/Ad Hoc. |
| `exportOptionsPlist error for key 'method'` | Use `release-testing` for Ad Hoc, `debugging` for Development, or export once from Xcode and reuse its generated `ExportOptions.plist`. |
| `The operation couldn’t be completed. Unable to log in with account` | Sign in to Xcode with the paid Apple Developer account and run with `-allowProvisioningUpdates`. |

## Versioning

The current source and release audit are pinned to `MARKETING_VERSION 2.0` and `CURRENT_PROJECT_VERSION 16`; CI builds `FTCTeamHub-2.0-16-unsigned.ipa`. An Xcode archive from this tree carries `2.0 (16)`, and the next App Store workflow run (run 6) also produces build 16 because the workflow uses `10 + run number`. Changing the version or build number requires updating `project.yml`, the expected value in `scripts/static-audit.py`, and the source manifest, then committing before archiving. Do not describe the old `release/` 1.5 (10) archives as containing 2.0.
