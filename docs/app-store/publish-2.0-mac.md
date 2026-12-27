# Publish FTC Workspace 2.0 from your Mac — beginner guide

**Updated:** 2026-12-26
**App:** Team Hub / App Store name `FTC Workspace` · version **2.0** · build **16** · bundle ID `com.wildcircuits36611.teamhub`
**Repository:** `absingh-code/ftc-APP-Abhi`, branch `main` · **Apple Developer Team ID:** `63A8R325TS` · **Scheme:** `FTCTeamHub`
**This is the only path for build 16:** archive in Xcode on the Mac and upload to App Store Connect.

> **Do not start GitHub Actions run 6.** Do not click **Re-run failed jobs** or **Run workflow**. The GitHub Actions build route is **not used**. Build 16 was never uploaded by GitHub. **Apple rejects two uploads with the same build number**, so build 16 must come from the Mac only. Builds 13, 14 and 15 came from GitHub Actions. They are older. Do not submit build 15.

This guide is written for a first-time Xcode user. Each step says what to click, what you should see when it worked, and what to do if it fails. Do the steps in order. The short step list is in [`publish-2.0.md`](publish-2.0.md); the exact listing answers are in [`app-store-connect-listing.md`](app-store-connect-listing.md).

---

## Words you will see first (plain words)

| Word | Plain meaning |
|---|---|
| **Xcode** | Apple's free Mac app that builds the iPhone/iPad app and sends it to Apple. |
| **certificate** | A digital ID card from Apple for your developer team. It "signs" the app so Apple knows the app came from your team. Xcode gets it for you when you sign in and use automatic signing. |
| **provisioning profile** | A small file from Apple that joins three things: the app's bundle ID, your certificate and the app's permissions (here: Sign in with Apple). Xcode makes it when you choose the team and allow automatic signing. |
| **automatic signing** | An Xcode checkbox. When it is on, Xcode asks Apple for the certificate and the provisioning profile for you. You do not make them by hand. |
| **archive** | The finished, signed build that Xcode makes with **Product → Archive**. It is the thing you upload to Apple. |
| **upload** | Sending the archive to Apple's servers (App Store Connect). After the upload, Apple processes the build. |
| **TestFlight** | Apple's app on your iPhone/iPad. It installs test builds before the app is on the App Store. |
| **App Store Connect** | Apple's website at `appstoreconnect.apple.com`. You fill in the app page, pick the build, and submit for review here. It runs in a web browser, not in Xcode. |
| **App Review** | The Apple team that checks the app and its listing against the App Store Review Guidelines (Apple's rules for apps). They use the demo account you give them. |
| **bundle ID** | The app's permanent name for Apple: `com.wildcircuits36611.teamhub`. Never change it. |
| **Team ID** | Your paid Apple Developer team code: `63A8R325TS`. It can show next to a person's name; check the code in brackets. |
| **scheme** | The build recipe in Xcode. Ours is called `FTCTeamHub`. |
| **XcodeGen** | A small tool that creates the Xcode project file (`FTCTeamHub.xcodeproj`) from the repo file `project.yml`. The repo does not store the project file. |
| **Homebrew** (`brew`) | A free installer for Mac tools. You use it once to install XcodeGen. |
| **git** | The tool that downloads the code from GitHub and tracks changes. |
| **version / build** | `2.0` is the public version name. `16` is the build number for this upload. Apple uses the build number to tell uploads apart. Never upload the same build number twice. |

---

## Before you start

- **Mac:** macOS Tahoe **26.2 or newer** (Xcode 26.6 needs it). Apple silicon is recommended. On macOS 27, the App Store offers Xcode 27.x; it needs an Apple silicon Mac and macOS Tahoe 26.6 or newer. This project also builds on Xcode 27 (CI job `film-ipa`).
- **Xcode:** **26.6 or newer**. Uploads 13–15 were built with Xcode 26.6. Install the current Xcode from the Mac App Store (on macOS 27 it is Xcode 27.x). It is free. Free at least 30 GB of disk space (40 GB is safer).
- **Apple ID:** the one that owns the paid Apple Developer Program membership for team `63A8R325TS`, with the Account Holder or Admin role. Have the password and two-factor code ready.
- **Hardware:** an iPhone or iPad with a cable (iOS/iPadOS 17 or later), and a password manager.
- **Time:** about 30–45 minutes for the Mac part, then about 45 minutes of browser clicks while Apple processes the build, then about 45–60 minutes for the TestFlight part. Apple review usually takes **24–48 hours** after you submit.

---

# Part 1 — On the Mac in Xcode

Xcode work starts at Step 1 and **ends at Step 9**, when you see **"Upload succeeded."** Then go to Part 2.

## Step 1 — Check macOS and install Xcode

1. Click the Apple menu (top-left) → **About This Mac**. Look at the macOS version.
2. If it is older than **macOS Tahoe 26.2**: Apple menu → **System Settings → General → Software Update** → install the update. Wait for the restart.
3. Open **App Store** → search **Xcode** → click **Get** / **Install**. The download is large; wait for it.
4. Open **Xcode** once. If it asks to install additional components, click **Install** and enter your Mac password. If it asks to agree to the license, click **Agree**.
5. Open **Terminal** (Applications → Utilities → Terminal; or press Cmd+Space and type "Terminal") and type:
   ```bash
   xcode-select -p
   xcodebuild -version
   ```
6. **You should see:** `/Applications/Xcode.app/Contents/Developer` and `Xcode 26.6` (or a newer number, for example Xcode 27.3 on macOS 27).
7. **If it fails:**
   - `xcode-select: error: tool 'xcodebuild' requires Xcode, but active developer directory '/Library/Developer/CommandLineTools' is a command line tools instance` → only the small Command Line Tools are installed, not Xcode. Install Xcode from the App Store (item 3), open it once (item 4), then run the two commands again.
   - `command not found` → Xcode is not installed yet, or it is still downloading.
   - "Xcode requires a newer macOS" → update macOS first (item 2).
   - Xcode is installed and opened, but `xcodebuild -version` still shows the Command Line Tools error → switch the active developer folder: `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`, type your Mac password (it does not show on screen), press Return, then run `xcodebuild -version` again.
   - The download stops → check internet and disk space, then resume it in App Store.

## Step 2 — Install git, Homebrew and XcodeGen

1. In Terminal, check git:
   ```bash
   git --version
   ```
   **You should see:** a line like `git version 2.x.x`. If macOS offers to install the command line developer tools, click **Install** and wait.
2. Check Homebrew:
   ```bash
   brew --version
   ```
   **You should see:** `Homebrew 4.x.x` or newer. If it says `command not found`, install it with this one line:
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
   Type your Mac password when asked. At the end it prints two lines that start with `echo` and `eval` (they add `brew` to your PATH). Copy and run those two lines, then close Terminal and open a new Terminal window.
3. Install XcodeGen:
   ```bash
   brew install xcodegen
   ```
   Then check it:
   ```bash
   xcodegen --version
   ```
4. **You should see:** a version number, for example `2.44.1`.
5. **If it fails:** `brew: command not found` → you did not run the two lines Homebrew printed, or you did not open a new Terminal window. Do not use `sudo` with Homebrew.

## Step 3 — Download the project

In Terminal, choose one of these.

**If this Mac does not have the project folder yet:**
```bash
cd ~
git clone https://github.com/absingh-code/ftc-APP-Abhi.git
cd ftc-APP-Abhi
```

**If you already have the folder (for example `~/ftc-APP-Abhi`):**
```bash
cd ~/ftc-APP-Abhi
git checkout main
git pull --ff-only
```

Now check:
```bash
git log --oneline -3
git status
```

- **You should see:** branch `main`. The newest commit is the docs commit that adds `publish-2.0-mac.md`. `git status` says "nothing to commit, working tree clean".
- The app code itself is commit `8a8623a` (version 2.0, build 16). Later commits changed docs only.
- **If it fails:** `git pull` says local changes would be overwritten → you did not edit anything, so run `git stash` and then `git pull --ff-only` again. If the folder is broken, clone again into a new folder name.

## Step 4 — Create the Xcode project

Still in the project folder in Terminal:
```bash
xcodegen generate
open FTCTeamHub.xcodeproj
```

- **You should see:** Terminal prints `Created project at .../FTCTeamHub.xcodeproj`, and Xcode opens. The first time, Xcode downloads packages (Firebase, GoogleSignIn, MLX) and shows a progress bar at the top. Wait until it finishes and the top bar says **Ready**.
- **If it fails:** `xcodegen: command not found` → go back to Step 2. Package download fails → check the internet, then in Xcode choose **File → Packages → Resolve Package Versions** and wait (it can take several minutes).
- The generated `FTCTeamHub.xcodeproj` is ignored by git. Do not commit it and do not change `project.yml`.

## Step 5 — Sign in with your Apple ID in Xcode

1. In the Xcode menu bar: **Xcode → Settings…** (Cmd+,).
2. Open the **Accounts** tab → click **+** (bottom-left) → **Apple ID** → **Continue**.
3. Sign in with the Apple ID that owns the paid Apple Developer Program membership. Finish two-factor authentication.

- **You should see:** the account in the list, and a team whose role says Account Holder or Admin. The team may show as a person's name (for example "Vivek Kadam", the name on the Apple Distribution certificate from builds 13–15). Step 6 shows how to pick the right name and check Team ID `63A8R325TS`.
- **If it fails:** "Unable to sign in" → check your Apple ID password and two-factor code. No team appears, or the role is not Account Holder or Admin → you signed in with the wrong Apple ID. Sign in with the account that enrolled in the Apple Developer Program. To check the team ID, open developer.apple.com/account → **Membership details**.

## Step 6 — Set the scheme, automatic signing, team and capabilities

1. At the top of the Xcode window (toolbar), click the **scheme** menu (left of the Run ▶ button) and choose **FTCTeamHub**. If you do not see it, choose **Product → Scheme → FTCTeamHub**.
2. In the left sidebar (Project navigator), click the blue project icon **FTCTeamHub** at the top.
3. In the middle pane, under **TARGETS**, select **FTCTeamHub** (not PROJECT).
4. Open the **Signing & Capabilities** tab.
5. Tick **Automatically manage signing**.
6. In the **Team** menu, choose your paid team. Xcode may show it by **name only** (for example "Vivek Kadam"; some versions add the Team ID in brackets — both are fine). Pick the name that matches the **Team Name** (or **Entity Name**) on developer.apple.com/account → **Membership details**; the Team ID there must be `63A8R325TS`. Do **not** choose "Personal Team": that is the free team and it cannot sign this app.
7. Open the **General** tab.

- **You should see:** Bundle Identifier `com.wildcircuits36611.teamhub`; the Team name (with or without the number in brackets); Signing Certificate "Apple Development"; the capability **Sign in with Apple** in the list; Version `2.0`; Build `16`. The red "requires a development team" message is gone.
- **If it fails:** a yellow or red signing warning that says "Communication with Apple failed", "Your team has no devices from which to generate a provisioning profile", or "No profiles for 'com.wildcircuits36611.teamhub' were found" → click **Try Again** once. If it comes back, do Step 7, then return here. Xcode asks to change the Bundle Identifier → click **Cancel**; the bundle ID must stay `com.wildcircuits36611.teamhub`. Version or Build shows a different number → stop and check `git log --oneline -1`; do not archive with another number.
- **Warnings you can ignore:** the yellow "Update to recommended settings" warning in the left sidebar, the yellow warning count in the top toolbar, and warnings under `mix-swift_Cmlx` (for example "Constexpr if is a C++17"). Do **not** click "Update to recommended settings" now. If its sheet opens with **Cancel** and **Perform Changes**, click **Cancel**. They do not stop the build or the archive.

## Step 7 — Register an iPhone (only if Step 6 asked for a device or a provisioning profile)

Do this step only if Step 6 shows a profile or device error. Xcode needs one registered device before it can make a development provisioning profile with Sign in with Apple. The team had no registered device when builds 13–15 were uploaded.

1. Plug an iPhone or iPad (iOS/iPadOS 17 or later) into the Mac with a cable. Unlock it. If the phone asks "Trust This Computer?", tap **Trust**.
2. In Xcode's top toolbar, open the destination menu (next to the Run ▶ button). It may show a simulator name such as "iPhone 18 Pro" now. Select **your iPhone** under the device list (not a simulator). If Xcode shows a **Register Device** button under Signing or in a pop-up, click it.
3. Click **Run ▶**. Xcode registers the device, creates the provisioning profile, builds the app and installs it on the phone.
4. If the iPhone asks to trust the developer: **Settings → General → VPN & Device Management** → trust "Apple Development: …". On iOS 16 or later, turn on **Settings → Privacy & Security → Developer Mode** and restart the phone when asked.

- **You should see:** the Xcode toolbar shows `FTCTeamHub → <your iPhone>`, the build finishes, and the FTC Workspace app opens on the phone.
- **Then check:** open **Signing & Capabilities** again. The "Communication with Apple failed" and "No profiles …" warnings are gone.
- **If it fails:** "device not paired" → re-plug, unlock, tap Trust. "Developer Mode disabled" → turn it on and restart. "Could not launch" → if Xcode already says the device is registered, that is enough; continue below. No iPhone/iPad available → see the troubleshooting table at the end (manual signing).
- **Now change the destination at the top back to Any iOS Device (arm64).**

## Step 8 — Archive

1. Check the top toolbar: the destination must be **Any iOS Device (arm64)**. Open **General** and confirm Version `2.0` and Build `16`. Open **Signing & Capabilities** and confirm the device and profile warnings are gone.
2. In the menu bar choose **Product → Archive**. The build runs for 5–15 minutes.
3. If Xcode asks to trust the pinned MLX package plugin, click **Trust & Enable**.
4. When it finishes, the **Organizer** window opens on the **Archives** tab. (You can reopen it with **Window → Organizer**.)

- **You should see:** an archive named `FTCTeamHub 2.0 (16)` with today's date and time.
- **If it fails:** compile error → confirm you are on `main` and `git status` is clean. "No such module …" → **File → Packages → Resolve Package Versions**, then **Product → Clean Build Folder** (Shift+Cmd+K), then archive again. A provisioning-profile error again → repeat Step 7, then make sure the destination is **Any iOS Device (arm64)**. "No signing certificate Apple Distribution" → Xcode → Settings → Accounts → select the team → **Manage Certificates…** → **+** → **Apple Distribution**; or let Xcode create it at upload in Step 9.

## Step 9 — Upload to App Store Connect

1. In the Organizer, select the `FTCTeamHub 2.0 (16)` archive.
2. Click **Distribute App** (right side).
3. Choose **App Store Connect** (Xcode 26 or 27 may label the choice **TestFlight & App Store** or similar with an App Store Connect / Upload option) → **Next**.
4. Choose **Upload** (the button may say **Distribute** or **Next** depending on the Xcode 26 or 27 screen) → **Next**.
5. If an **options screen** appears: tick **Upload your app's symbols**. If **Manage version and build number** is ticked, untick it → **Next**. (Xcode 27 may skip this screen.)
6. If a **signing screen** appears: choose **Automatically manage signing** → **Next**, and select the team ending in **(63A8R325TS)** → **Next**. (Xcode 27 may skip this screen and use the team you picked in Step 6.)
7. If a **review screen** appears: check **Version `2.0`**, **Build `16`** and bundle ID `com.wildcircuits36611.teamhub` → click **Upload**. (Xcode 27 may go straight to the upload.)
8. Wait 5–15 minutes while Xcode uploads.

- **You should see:** a green check mark and **"Upload succeeded."** Click **Done**. The Organizer then shows your archive with status **Uploaded to Apple**, version **2.0 (16)**, build number **16** and identifier `com.wildcircuits36611.teamhub`. Xcode 27 may skip some extra bundle ID or option screens; the Organizer status is the proof that it worked.
- **About the "Upload Symbols Failed" warnings:** Xcode may show five warnings: "The archive did not include a dSYM for FirebaseFirestoreInternal.framework / absl.framework / grpc.framework / grpcpp.framework / openssl_grpc.framework". A dSYM is a debug-symbol file used to read crash reports. These five frameworks are Firebase's prebuilt binaries and ship without dSYMs. The warnings do not block the upload. Build 13's upload log had the same five missing dSYMs and Apple accepted the upload; this build has the same Firebase 12.6.0 frameworks. Ignore them and do not upload again. On future builds, leave **Upload your app's symbols** ticked; the warning only means crash reports from those Firebase frameworks may not show full function names.

**Xcode ends here.** Do not archive or upload build 16 again. App Store Connect will reject a second upload with the same build number.

- **If it fails:**
  - "You already have a build with the same number" or "redundant binary" → build 16 is already uploaded. Go to App Store Connect → TestFlight and use **2.0 (16)**. Do not upload it again. A new upload needs build 17 (change `CURRENT_PROJECT_VERSION` from `16` to `17` in `project.yml`, tell me first).
  - Xcode offers to change the version or build number → click **Cancel**, check the General tab shows `2.0` and `16`, and archive again. Never let Xcode pick a new build number.
  - "No Apple Distribution certificate" → Xcode → Settings → Accounts → select the team → **Manage Certificates…** → **+** → **Apple Distribution**.
  - "Agreements, Tax, and Banking" warning → sign the paid apps agreement in App Store Connect → **Business** → then upload again.
  - Network error → click **Retry**. "No suitable application records were found" → wrong bundle ID or team; check `com.wildcircuits36611.teamhub` and `63A8R325TS`.

---

# Part 2 — In App Store Connect while Apple processes build 16

Apple processes the upload for about **10–30 minutes**. Do Steps 10–17 in a web browser while you wait. Sign in at https://appstoreconnect.apple.com → **Apps** → **FTC Workspace**.

## Step 10 — Check the two public legal links (2 min)

Both pages are public. They returned HTTP 200 in a signed-out check on 2026-12-24.

- **Privacy Policy URL:** `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/privacy-policy.md`
- **Support URL:** `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/support.md`

Open both in a private browser window. **You should see:** the Privacy Policy page and the Support page.

Where they go: the Privacy Policy URL goes on the **App Privacy** page (Step 16). The Support URL goes on the **version 2.0** page (Step 13). If App Information also shows a Privacy Policy URL field, paste the same link there.

- **If it fails:** a 404 page → check the URL spelling. The repo is public, so no login is needed. If GitHub is slow, wait a minute and reload.
- **Why:** App Store Connect requires both URLs. Apple rejects under Guidelines 5.1.1 and 2.3 when the privacy policy link is dead, empty, or only inside the app. The app itself shows bundled copies in Settings → Legal & Support; it does not open these links.

## Step 11 — Firebase: enable Sign in with Apple (10 min)

Google sign-in is on the sign-in screen, so Apple requires Sign in with Apple too (Guideline 4.8). The app code, the App ID, the Services ID and the Sign in with Apple key are already done. Only the Firebase fields are left.

1. Open the Firebase console (https://console.firebase.google.com) → project `wild-circuits-team-hub` → **Authentication** → **Sign-in method** → **Apple** → enable it.
2. Fill in:
   - **Services ID:** `com.wildcircuits36611.teamhub.web`
   - **Apple Team ID:** `63A8R325TS`
   - **Key ID** and **private key:** from your **Sign in with Apple key** (Apple Developer → Certificates, Identifiers & Profiles → **Keys**). This is not the App Store Connect API key.
   - **Return URL:** `https://wild-circuits-team-hub.firebaseapp.com/__/auth/handler`
3. Optional quick check: in the Apple Developer portal, open the Services ID `com.wildcircuits36611.teamhub.web` and confirm it lists that same return URL. Confirm the App ID `com.wildcircuits36611.teamhub` has **Sign in with Apple** on.
4. Click **Save** and wait 2 minutes.

- **You should see:** Apple shows **Enabled** in Firebase → Authentication → Sign-in method. The real test is on build 16 in Step 22: **Sign in with Apple** signs you in.
- **If it fails:** "invalid key" → paste the full private key text, starting with `-----BEGIN PRIVATE KEY-----`, with its matching Key ID. "invalid return URL" → confirm the project ID is `wild-circuits-team-hub` and the URL ends in `/__/auth/handler`. Lost the key file → Apple Developer → Keys → add a new key with Sign in with Apple on, then use the new Key ID and file (Apple lets you download a key only once).
- **Why:** an Apple sign-in button that fails is a rejection risk.

## Step 12 — App Information (5 min)

App Store Connect → **Apps** → **FTC Workspace** → **App Information**.

| Field | Value |
|---|---|
| Name | `FTC Workspace` |
| Subtitle | `Robotics team command center` |
| Primary category | **Productivity** |
| Secondary category | **Education** (optional) |
| Content rights | The app shows public FTC event, match and team data from FTCScout (credited in the app and description). Answer that the app uses third-party content and that you have the rights you need. |

Platform stays **iOS only**. Do not tick macOS. If several platforms show, leave only iOS. The record values should read: primary language **English (U.S.)**, bundle ID `com.wildcircuits36611.teamhub`, SKU `wildcircuits-teamhub-2`. Do not look for Copyright or Support URL here. Both are on the version 2.0 page (Step 13).

- **You should see:** your values after you click **Save**.
- **If it fails:** a greyed-out Bundle ID or SKU is normal (Apple does not let you edit them after creation). Category will not save → pick from the list and save again.
- **Why:** the listing must match the app (Guideline 2.3). Keep the "not affiliated with FIRST" line in the description.

## Step 13 — Version 2.0 page: text, support URL, build 16, manual release (10 min)

Open **Apps → FTC Workspace**. In the left sidebar under **iOS App**, look at the version name.

**If the sidebar says 1.0:** rename it to **2.0** first (new records start at 1.0). Open the version page and use the version number edit control, or click **+** next to **iOS App** and create version `2.0`. The build cannot be attached while the page says another version.

Copy the text from `docs/app-store/app-store-listing.md`:

- **Promotional text:** `Match-day briefings, scouting, engineering records, team chat, robot readiness and coordinator-only finance in one native workspace for FTC teams.`
- **Description:** open `docs/app-store/app-store-listing.md` (on the Mac: `open -e ~/ftc-APP-Abhi/docs/app-store/app-store-listing.md`) → section **Description (copy-paste plain text)**. Copy from `Team Hub gives a FIRST Tech Challenge team...` down to `...verify official results with FIRST.` Do not copy the fence lines (the lines with three backticks). Paste the text into the Description field. It has no asterisks or backticks, because App Store Connect shows plain text only. Keep the closing "not affiliated with FIRST" paragraph and the creator credit.
- **Keywords:** `FTC,robotics,team,scouting,engineering,notebook,workspace,budget,inventory,competition`
- **Support URL:** the Support link from Step 10. **Marketing URL:** leave blank.
- **Build:** click **Select a build** (or **+** next to Build) → choose **2.0 (16)** → **Done**. If 2.0 (16) is not listed yet, wait — it shows 10–30 minutes after the upload. Come back and pick it. Do not choose 2.0 (15).
- **What's New in This Version** (shown only if present): `First public release of Team Hub 2.0: match-day tools, scouting, engineering notebook, team chat, robot readiness, parts catalog and coordinator-only finance. Free, with no ads or tracking.`
- **Copyright:** `2026 Aabheer Singh`. Apple adds the © symbol itself, so do not type ©.
- **Release option:** **Manually release this version**.

- **You should see:** the version title **2.0**, the Build section shows **2.0 (16)**, the copyright shows **2026 Aabheer Singh**, and the release option shows **Manually release this version**.
- **If it fails:** 2.0 (16) is still missing after 30–60 minutes → open **TestFlight → iOS** and check the build status in Step 18. If TestFlight says **Missing Compliance**, answer the export question: **exempt encryption only** (the app sets `ITSAppUsesNonExemptEncryption = false`). If the build shows another status, ask me.
- **Why:** selecting build 16 ties the listing to the checked build. Manual release lets you publish at a time you choose after Apple approves.

## Step 14 — Screenshots (10 min)

On the version **2.0** page, scroll to **App Previews and Screenshots**. In Finder on the Mac, open the folder `ftc-APP-Abhi/docs/app-store/screenshots/`.

| Slot in App Store Connect | Folder | Pixel size | Needed? |
|---|---|---|---|
| iPhone with Dynamic Island (medium display) — may show as iPhone 6.3-inch | `iphone-medium/` | 1206 × 2622 | **Required** |
| iPad 13-inch display | `ipad/` | 2064 × 2752 | **Required** (the app supports iPad) |
| iPhone with Dynamic Island (large display) — may show as iPhone 6.9-inch | `iphone/` | 1320 × 2868 | Optional (extra set) |

For each set, open its folder, select all ten files in filename order (`01-home-dark.png` first, `10-settings-about-light.png` last), and drag them onto the matching slot at once. App Store Connect keeps the filename order.

- **You should see:** each slot shows 10 images, with the Home screen first. If your App Store Connect uses different slot names, match by pixel size.
- **If it fails:** "wrong size" → the set went into the wrong slot; delete it and drop from the correct folder. A required set that stays empty blocks submission.
- **Why:** a missing required set, a wrong pixel size or a screenshot that does not match the app blocks submission (Guideline 2.3).

## Step 15 — Age rating (3 min)

**App Information → Age Ratings → Set Up Age Ratings**.

- In the first list (in-app controls and capabilities), select **only**:
  - **User-Generated Content: Yes**
  - **Messaging and Chat: Yes**
  - **No** for everything else: Parental Controls, Age Assurance, Unrestricted Web Access, Social Media, Social Media Disabled for Users Under 13, Shared Location, Advertising, Dating and Relationships (if shown).
- **Mature Themes → Profanity or Crude Humor: Infrequent** (teammates type chat text; the content filter blocks severe terms).
- Every other content question: **None** or **No**.
- The calculated rating is **9+**. Choose **Override to Higher Age Rating → 13+**, because the Terms of Use require users to be at least 13.
- Age Suitability URL: leave blank. Do **not** select **Made for Kids** or the Kids Category. Click **Save**.

- **You should see:** the Age Rating shows **13+**.
- **If it fails:** "answers missing" → one section still has no answer; open each section. Never choose an age under 13.
- **Why:** Apple requires the age rating to agree with your Terms of Use.

## Step 16 — App Privacy (10 min)

**App Store Connect → App Privacy → Get Started** (if answers already exist, click **Edit** instead) → **"Yes, we collect data from this app"** → **Next**.

Select these **12 data types** (under 8 categories):

- **Contact Info:** Name, Email Address, Phone Number
- **Financial Info:** Other Financial Info
- **Location:** Coarse Location
- **User Content:** Emails or Text Messages, Other User Content
- **Identifiers:** User ID, Device ID
- **Usage Data:** Other Usage Data
- **Other Data:** Other Data Types
- **Diagnostics:** Other Diagnostic Data

For each type, set:

| Data type | Purposes | Linked to the user? | Tracking? |
|---|---|---|---|
| Name, Email Address, Phone Number, Other Financial Info, Coarse Location, Emails or Text Messages, Other User Content | App Functionality | Yes | No |
| User ID, Other Data Types | App Functionality, Analytics | Yes | No |
| Device ID, Other Usage Data | Analytics | Yes | No |
| Other Diagnostic Data | Analytics | **No** | No |

Click **Save**. Set the **Privacy Policy URL** from Step 10 on this page. Click **Publish** and confirm.

- **You should see:** the preview shows **Data Used to Track You** with no rows, 11 types under **Data Linked to You**, and Other Diagnostic Data under **Data Not Linked to You**. App Privacy shows **Published**.
- **If it fails:** Publish is grey → the Privacy Policy URL is missing or one data type has no answer; open each type. Phone Number, Coarse Location, Device ID, Other Usage Data and Other Data Types come from the GoogleSignIn SDK inside the app — keep them.
- **Why:** App Privacy must match the app's privacy files and the policy (Guidelines 5.1.1 and 2.3). Marking any type as tracking would add a rule you do not have.

## Step 17 — Pricing and availability, Vision Pro off (5 min)

**App Store Connect → Pricing and Availability**:

- **Price: Free.** If it is not Free: **Price Schedule → Add Pricing → Base Country or Region: United States → Price: Free (0 USD) → Next → Confirm**.
- **Tax Category:** keep the default **App Store software**. Add no in-app purchases or subscriptions.
- **Availability: All Countries or Regions.** **App Availability → Set Up Availability → All Countries or Regions → Next → Confirm**.
- **Distribution Methods:** **Public**.
- **iPhone and iPad Apps on Apple Silicon Mac:** keep **Make this app available** ON.
- **Apple Vision Pro:** compatible iPhone and iPad apps are listed on Vision Pro by default. Scroll to **Apple Vision Pro Availability**, untick **"Make this app available on Apple Vision Pro"**, and click **Save**.
- **Pre-order:** no.

- **You should see:** Price shows Free, availability shows all countries and regions, and the Vision Pro box stays unticked after you reload the page.
- **If it fails:** Save error → a required field is empty; fill it and save again. Vision Pro box comes back on → untick it and click Save again.
- **Why:** the app is free with no purchases, and its layout was not tested on Vision Pro.

---

# Part 3 — On iPhone and iPad with TestFlight

Do these steps when TestFlight shows **2.0 (16)** as ready (about 10–30 minutes after the upload).

## Step 18 — Confirm build 2.0 (16) in TestFlight

1. App Store Connect → **TestFlight → iOS**. Look for **2.0 (16)**.
2. If it says **Missing Compliance**, click **Manage** beside the build and answer the export question: **exempt encryption only** (the app uses only HTTPS/TLS; `ITSAppUsesNonExemptEncryption = false` is in the app).
3. Add yourself as an internal tester: **Internal Testing** → **+** → name the group (for example `Reviewers`) → **Create** → **Invite Testers** (or **Add Testers**) → tick your own name → **Add** → **Add Builds** → select **2.0 (16)** → **Next** → type a short **What to Test** (for example `Reviewer demo workspace. Check roles, chat report and finance limits.`) → **Add**. (Internal testers do not need Beta App Review.)
4. On the iPhone and the iPad: install **TestFlight** from the App Store, accept the invite, then install **FTC Workspace 2.0 (16)**.

- **You should see:** the app opens, and **Hub → Settings → About Team Hub** shows version **2.0**, build **16**. Because the version 2.0 page already lists build **2.0 (16)**, Apple finished processing it.
- **If it fails:** still "Processing" after 1 hour → check your email for a message from Apple. If an older build is installed, let TestFlight update it or delete the old app first. No invite email → confirm your email is in the internal group. 2.0 (16) not in the list → confirm you clicked **Add Builds** for the group.

## Step 19 — Create the Review Admin account and seed the demo workspace (20 min)

Use two Gmail `+` aliases that arrive in your own inbox (for example `yourname+reviewadmin@gmail.com` and `yourname+reviewviewer@gmail.com`), two different passwords (12–16 characters), and one workspace code (4–64 lowercase letters, numbers or hyphens, for example `review-wildcircuits-2026`). Keep all three in your password manager. **Never put them in this repository, chat, screenshots or issues.**

1. **Admin account:** open **FTC Workspace 2.0 (16)** → **Agree & Continue** → **Continue with Email** → **Create an Account** → Your name `Review Admin`, admin email, password, tick the agreement → **Create Account** → open the email link → **I've Verified My Email**.
2. **Create the team:** **Team Access → Create a Team** → Team name `Wild Circuits Reviewer Demo`, FTC team number `36611`, workspace code → **Create Team**.
3. **Seed sample records** (full field list in `app-store-connect-listing.md` section 7B):
   - **Hub → Work → Add Task:** `Replace intake rollers before League Meet 1`, Status `To Do`, Priority `High`, Subsystem `Intake`, turn on **Due date** → **Save**.
   - **Hub → Work → Notebook → Add Notebook Entry:** tap **Insert Template** or type `Subsystem: Intake` / `Decision: 4:1 gear ratio` → **Save**.
   - **Hub → Pit → Parts Inventory → Add Part:** `goBILDA 5203 Series Yellow Jacket Motor`, Location `Build room shelf A`, Quantity `4` → **Save**.
   - **Hub → Pit → Robot Issues → Report an Issue:** `Sample: intake roller slipping`, short text, pick Subsystem and Severity → **Save**.
   - **Hub → Meetings & Minutes → New meeting:** `Sample build meeting`, Agenda `Review intake and budget.`, What happened? `Approved the sample motor order.` → **Save**.
   - **Hub → Finance & Budget → Set a budget:** `Parts & Materials`, Planned amount `500` → **Save**. Then top-right **+ → Record expense:** Amount `120.00`, Status `Approved`, category `Parts & Materials`, Vendor `goBILDA`, Purpose `Sample order: motors` → **Save**.
   - **Hub → Team Chat:** send `Welcome to the reviewer demo workspace.`
   - Optional scouting report: **Events** → open an event with a schedule → **Scout → New Match Report** → pick a match and team → **Save**. Skip it if no schedule loads.

- **You should see:** the workspace opens from Team Access, and **Finance & Budget** shows the $120 sample expense.
- **If it fails:** the verification email does not arrive → check spam, resend it, and verify again. "workspace code already in use" → pick another lowercase code and save it in your password manager.

## Step 20 — Create the Review Viewer account and check the limits (10 min)

1. Still signed in as Review Admin: **Hub → Invite a Teammate** → viewer email (exactly) → select **Viewer** → **Create Invitation** → **Done**. The app does not send email.
2. **Hub → Settings → Sign Out** → confirm → **Continue with Email → Create an Account** → Your name `Review Viewer`, viewer email, password, tick the agreement → **Create Account** → verify the email.
3. **Team Access → Join a Team** → workspace code → **Accept Invitation**.
4. Check the Viewer limits: Hub has **no Finance & Budget, Procurement or Message Reports** row. **Hub → Operations Overview** shows the restricted-finance notice. Open a task; **Save** stays disabled. In **Hub → Team Chat**, tap **Report** on the admin's message and submit a reason.
5. Sign out, sign in as `Review Admin` → **Hub → Message Reports** shows the report; add a review note. Leave the app signed in as `Review Admin`.

- **You should see:** the Viewer sees no finance rows; the admin sees the report.
- **If it fails:** "invite not found" → the viewer email must match exactly, and the code must match. The Viewer can see finance → the invite used the wrong role; revoke it and invite again as **Viewer**.
- **Why:** the reviewer signs in (Guideline 2.1). The Viewer proves the finance restriction; the report proves chat moderation (Guideline 1.2).

## Step 21 — App Review Information and Notes (10 min)

App Store Connect → version **2.0** page → **App Review Information**.

1. **Contact Information:** first name, last name, phone number with country code (for example `+1 555 010 0000`), and an email you check daily.
2. **Sign-In Information:** **Sign-in required: Yes**. **User name:** the `Review Admin` email. **Password:** the `Review Admin` password. App Store Connect has only one username/password pair, so the admin goes here.
3. **Notes:** open `APP_STORE_SUBMISSION_GUIDE.md` section 4, copy the block in the `text` fence (it starts "Team Hub (App Store name: FTC Workspace) is a free team workspace app..." and ends "Sign in with Apple and Google need real provider accounts and a network connection."), and replace these five placeholders:
   - `<admin-email>`, `<admin-password>`
   - `<viewer-email>`, `<viewer-password>`
   - `<workspace-code>`
4. The block with placeholders is about **3,200 bytes**; the Notes limit is **4,000 bytes** (bytes, not characters). With real values it is usually about 3,250 bytes. Keep both account rows and the "Account required" paragraph.
5. **Attachment:** leave empty. **Export compliance:** exempt encryption only (HTTPS/TLS). `ITSAppUsesNonExemptEncryption = false` is in the app.

- **You should see:** the Sign-In Information shows the admin email, and no `<...>` placeholders remain in Notes.
- **If it fails:** "Notes is too long" → shorten the longer "WHAT TO TEST" lines (for example item 7 and item 8). Never remove the account rows or the "Account required" paragraph. Keep both demo accounts and the workspace active until review finishes, and do not change their passwords.
- **Why:** the reviewer signs in with these exact values. Most "could not sign in" rejections come from a wrong password, a wrong viewer email, or a missing workspace code in Notes.

## Step 22 — Rehearse on build 16 (15 min)

1. On the iPhone and the iPad: open TestFlight → **FTC Workspace 2.0 (16)**. Open **Hub → Settings → About Team Hub**: it must show version **2.0**, build **16**.
2. Tap **Sign in with Apple** (enabled in Step 11), then Google, then email. Use a spare account you can delete afterward for Apple and Google — not the demo admin.
3. Sign in with the exact values in **Sign-In Information** (`Review Admin`). Check: no verification screen, the workspace opens, **Finance & Budget** shows the $120 sample expense.
4. Sign in with the Viewer values. Check: the workspace is listed, finance is restricted, **Save** is disabled in a task editor, and **Report** and **Block** show on the admin's chat message.
5. Test **Settings → Delete Account** with a spare account you create yourself. **Do not delete the demo accounts.**
   - A fresh account with no team shows identity confirmation, **Type DELETE to confirm**, and **Delete Account Permanently**. Finish it and confirm you return to the sign-in screen.
   - The **Ownership handoff** picker appears only when the account is the only administrator of a team that has another active member. To see it, create a throwaway team, invite a second active member (for example your admin account as Member), then start deleting the throwaway admin: pick a **New administrator**, and the delete button turns on.
6. **If any step fails, fix it before you submit.** If the fix is outside the app (Firebase provider, data), rebuild nothing. If the app code must change, tell me first: it needs a new build (build 17) from a new archive.

- **You should see:** every flow above works on both devices, and the app is left signed in as `Review Admin`.
- **Why:** the reviewer runs these same flows. A crash or a broken sign-in is a rejection under Guideline 2.1.

---

# Part 4 — Submit, wait, release

## Step 23 — Submit for App Review

1. Open the version **2.0** page in App Store Connect. Check that no section shows a missing-item warning: screenshots, build **2.0 (16)**, age rating, App Privacy (Published), pricing, availability, export compliance, App Review Information.
2. Click **Add for Review** (top right). If a dialog asks what to include, select version **2.0** and confirm. The status becomes **Ready for Review**. The app is not sent yet.
3. Open the **Draft Submission** panel (bottom right of the page) and click **Submit for Review**.
4. **You should see:** the version status changes to **Waiting for Review**, then **In Review** when Apple starts. Apple sends a confirmation email. **Apple review usually takes 24–48 hours** after you submit, sometimes longer.
5. **If Submit is grey:** a missing item is listed at the top of the page; open each item and fill it. If it says export compliance is missing, answer "exempt encryption only".
6. **If Apple asks a question or rejects:** reply the same day in the **Resolution Center**. Give short facts and exact steps. Do not upload a new build unless Apple asks or the app itself needs a fix. Keep both demo accounts active and do not change their passwords while the review is open.

## Step 24 — Release after approval

1. Watch your email and App Store Connect → **Resolution Center** every day.
2. When Apple approves: the version status is **Pending Developer Release**, because you chose **Manually release this version**. Click **Release This Version** and confirm.
3. **You should see:** the status changes to **Processing for Distribution**. The app usually appears on the App Store within 24 hours.

---

## Why this should not get rejected

| Common rejection reason | What already protects you | What you must confirm on the Mac |
|---|---|---|
| **2.1 App completeness** — crash, dead end, sign-in fails | CI tests pass; backend is live; demo workspace is seeded | Build 16 installs from TestFlight; both demo sign-ins work; no dead buttons |
| **2.1 demo account fails** | Verified email/password accounts; Notes explain both roles | Rehearse the exact values; keep both accounts active; Viewer + code in Notes |
| **2.3 metadata / screenshots** | Listing text matches real features; 30 real screenshots | Upload the right sizes; select build 16, not 15; keep the "not affiliated with FIRST" disclaimer |
| **3.1.1 in-app purchases** | App is free; no purchases or external links | Add no in-app purchases |
| **4.8 login services** | Sign in with Apple button and entitlement are in the app | Finish the Firebase Apple provider (Step 11) and test Apple sign-in on build 16 |
| **5.1.1 privacy** | Manifest, policy and 12 App Privacy answers match | Publish App Privacy; open both legal links in a private window |
| **5.1.1(v) account deletion** | In-app **Settings → Delete Account** with reauthentication and handoff | Test it with a spare account |
| **1.2 user-generated content** | Private invited workspace, Terms with 13+ rule, Report/Block, coordinator removal | Keep the moderation text in Notes; test the Report flow |
| **5.1.4 kids** | App is not directed to children | Age rating 13+ override; do not pick Kids Category |
| **Export compliance** | `ITSAppUsesNonExemptEncryption = false` | Answer "exempt encryption only" if TestFlight asks |

## Do not do these

- **Do not start GitHub Actions run 6, do not click Re-run failed jobs, and do not click Run workflow.** GitHub Actions is not used for build 16.
- **Do not upload build 16 twice.** Apple rejects two uploads with the same build number.
- Do not submit build 2.0 (15). It lacks the security-pass fixes.
- Do not change the version `2.0`, build `16` or bundle ID `com.wildcircuits36611.teamhub`.
- Do not commit `FTCTeamHub.xcodeproj`, certificates, profiles or keys. `.gitignore` already covers them.
- Do not put real emails, passwords, phone numbers or the workspace code in this repository, issues, screenshots or chat.
- Do not delete the demo accounts, the demo workspace or the Viewer membership until Apple finishes the review.
- Do not add ads, analytics, tracking, in-app purchases or an account-free public feed.

## Mac troubleshooting table

| What you see | What it means | What to do |
|---|---|---|
| Xcode will not install, or asks for a newer macOS | macOS is older than Tahoe 26.2 | Update macOS (System Settings → General → Software Update), then install Xcode 26.6 or newer |
| `xcodebuild: requires Xcode, but active developer directory ... is a command line tools instance` | Only Command Line Tools are installed, or Xcode is not the active developer folder | Install Xcode from the App Store, open it once, then run `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` and check `xcodebuild -version` |
| `brew: command not found` | Homebrew is not on your PATH | Run the two `echo` / `eval` lines Homebrew printed, open a new Terminal window, check `brew --version` |
| `xcodegen: command not found` | XcodeGen is not installed | `brew install xcodegen` |
| `Communication with Apple failed` + `Your team has no devices from which to generate a provisioning profile` + `No profiles for 'com.wildcircuits36611.teamhub' were found` | The team has no registered device, so Xcode cannot make a development profile | Confirm the team ends in `63A8R325TS` and **Automatically manage signing** is ticked; do Step 7: plug in an iPhone/iPad, trust the Mac, select the device as the destination and click Run once (click **Register Device** if shown). Then select **Any iOS Device (arm64)** and archive |
| No iPhone or iPad to plug in | Xcode cannot register a device | Manual signing: in Apple Developer → Certificates create an **Apple Distribution** certificate; in Profiles create an **App Store** profile for `com.wildcircuits36611.teamhub` (with Sign in with Apple). Then in Signing & Capabilities untick **Automatically manage signing**, choose that certificate and profile, and archive. Ask me if this happens |
| Xcode asks to change the Bundle Identifier | Wrong target or wrong team | Click Cancel. The bundle ID must stay `com.wildcircuits36611.teamhub` |
| Xcode asks to trust the MLX package plugin | The project uses the pinned MLX package | Click **Trust & Enable** |
| "Update to recommended settings" sheet with Cancel and Perform Changes | Optional project-setting suggestion | Click **Cancel**. It is not needed; the build and archive work with the current settings. The yellow warning can stay; it does not block archive or upload |
| `You already have a build with the same number` / "redundant binary" | Build 16 is already uploaded | Do not upload 16 again. Use 2.0 (16) in TestFlight. A new upload needs build 17 |
| Xcode offers to change the version or build number at upload | "Manage version and build number" is on | Cancel; archive again; keep that option off; confirm Version 2.0 and Build 16 |
| No Apple Distribution certificate | Xcode has not created it yet | Xcode → Settings → Accounts → team → **Manage Certificates…** → **+** → **Apple Distribution** |
| Upload succeeded, but TestFlight says **Missing Compliance** | Apple needs the export answer | Open the build in TestFlight and answer **exempt encryption only** |
| "Upload Symbols Failed" for FirebaseFirestoreInternal, absl, grpc, grpcpp or openssl_grpc (no dSYM) | Firebase's prebuilt frameworks ship without debug-symbol files | Non-blocking warning. Build 13's upload log had the same five missing dSYMs and Apple accepted it; this build has the same Firebase 12.6.0 frameworks. Ignore it; never re-upload build 16 to silence it |
| TestFlight never shows 2.0 (16) | Processing is slow, or the upload failed | Wait 30–60 minutes; check email; confirm TestFlight shows only builds 13–15 so far. Do not re-upload 16 until you confirm 16 is not listed |
| Sign in with Apple fails on build 16 | Firebase Apple provider is not saved | Finish Step 11 and test again |

## Where the details live

| Need | Read |
|---|---|
| Short step list (same steps as this guide) | [`publish-2.0.md`](publish-2.0.md) |
| Exact answers for every listing field, App Privacy tables and demo-account walkthrough | [`app-store-connect-listing.md`](app-store-connect-listing.md) |
| Copy-paste review notes block and full App Privacy tables | [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md) |
| Name, subtitle, description, keywords | [`app-store-listing.md`](app-store-listing.md) |
| Screenshot files and how they were made | [`screenshots/README.md`](screenshots/README.md) |
| Full test plan and device checklist | [`submission-runbook.md`](submission-runbook.md) |
