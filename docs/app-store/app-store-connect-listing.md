# App Store Connect Listing — Team Hub 2.0: Exact Answers and Steps

**App:** FTC Workspace (`com.wildcircuits36611.teamhub`), version **2.0**, build **2.0 (16)**
**Updated:** 2026-12-24
**Use with:** [`app-store-listing.md`](app-store-listing.md) (name, subtitle, description, keywords, URLs, category), [`submission-runbook.md`](submission-runbook.md) (build, TestFlight, submit) and section 3 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md) (App Privacy tables).

This file gives the exact answer for each remaining App Store Connect field for version 2.0: build upload, App Privacy, age rating, pricing, availability, App Review Information, and the two review demo accounts. Enter real credentials and contact details **only in App Store Connect**. Values in angle brackets are placeholders; never commit passwords, phone numbers or verification links to this repository.

**Start here:** [`publish-2.0.md`](publish-2.0.md) is the single start-to-finish checklist from the current state to the live release. Use this page for the exact answer to each field.

## At a glance

| Field | Exact answer | Section |
|---|---|---|
| Build | **2.0 (16)** from `main` (app source `8a8623a`; later docs-only commits do not change the app). Upload with the **App Store signed release** workflow, run 6 (recommended; if a queued job is cancelled with no steps, click **Re-run failed jobs**), or with an Xcode archive. Use one path only. | 1 |
| App Privacy | **11 data types linked to the user + 1 type not linked**; **no tracking**; no ads. | 2 |
| Age rating | Select **User-Generated Content** and **Messaging and Chat** only; calculated rating **9+**; choose **Override to Higher Age Rating → 13+** because the Terms of Use require users to be 13 or older. Do not choose Made for Kids. | 3 |
| Pricing | **Free**. Tax category: keep the default **App Store software**. No in-app purchases, subscriptions or ads. | 4 |
| Availability | **All Countries or Regions** (175), **Public** distribution, iPhone and iPad, Apple silicon Mac on, Apple Vision Pro off. | 5 |
| App Review Information | **Sign-in required: Yes**. User name and password: the **demo administrator** account. Viewer account and workspace code go in **Notes** (limit **4,000 bytes**). | 6 |
| Demo accounts | Two verified email/password accounts (coordinator + Viewer) and one seeded workspace, created in the signed app. | 7 |
| Final order | Follow the 13-step order in section 8, including the hosted legal URLs and the Firebase Apple provider before you submit. | 8 |

---

## 1. Build 2.0 (16) — use GitHub Actions (recommended)

**Recommendation: upload build 2.0 (16) with the GitHub Actions workflow, not Xcode.** The **App Store signed release** workflow already built, signed, verified and uploaded builds 13, 14 and 15 with the same project and the same App Store Connect API key (all four Apple secrets are set). It needs no Mac, no local Xcode setup and no registered device. Run 6 builds **2.0 (16)** because the workflow uses `10 + run number`.

Use Xcode on the Mac (Option B in [`submission-runbook.md`](submission-runbook.md#option-b--archive-and-upload-in-xcode-on-your-mac)) only if you prefer to archive locally. Xcode automatic signing can stop with `Your team has no devices from which to generate a provisioning profile` because the team has no registered device; the fix is to connect an iPhone or iPad by cable, trust the Mac, select the device and tap **Run** once, then archive again. The workflow has no such problem.

**Do not use both paths.** App Store Connect rejects a second upload with the same build number. If **2.0 (16)** is already in TestFlight, skip this section.

### Steps — GitHub Actions (Option A)

1. Open App Store Connect → **TestFlight** → iOS. If build **2.0 (16)** is already listed, skip to section 2. (Build 2.0 (15) is the latest uploaded build; do not submit it for version 2.0.)
2. Open GitHub → **Actions** → **App Store signed release** → **Run workflow**.
3. Select branch **`main`**. Keep **Upload the signed build to App Store Connect / TestFlight** checked. Leave **build number** blank (run 6 = `2.0 (16)`); you may also type `16`.
4. Click **Run workflow** and wait 30–60 minutes.
5. If the job is cancelled after about 15 minutes with **no steps**, click **Re-run failed jobs**. The build number stays 16. (Run 6 attempt 1 was cancelled in the queue with no steps on 2026-12-24, and a re-run was started. Earlier queued jobs were also cancelled; the upload runs succeeded on a retry. A new run would be run 7 = build 17 unless you type `16` in the build number box, so use **Re-run failed jobs** on run 6.)
6. Confirm the run is green. Open artifact **`FTCTeamHub-app-store-6`** and check `release.txt` (uploaded to App Store Connect), `upload.log` (`Upload succeeded.`), `commit.txt` (equals `git rev-parse main` when you run the workflow; the app source is `8a8623a` plus any later docs-only commits) and `sha256.txt`.
7. Wait 10–30 minutes, then open App Store Connect → **TestFlight** → iOS → **2.0 (16)**. If it shows **Missing Compliance**, answer the export question: the app uses only exempt encryption (`ITSAppUsesNonExemptEncryption = false` in `Info.plist`).

### If you archive in Xcode instead (Option B)

Follow the seven Xcode steps in [`submission-runbook.md`](submission-runbook.md#option-b--archive-and-upload-in-xcode-on-your-mac) (pull `main`, `xcodegen generate`, team `63A8R325TS`, scheme `FTCTeamHub`, destination **Any iOS Device (arm64)**, version `2.0` build `16`, **Product → Archive**, Organizer → **Distribute App → App Store Connect**, keep **Upload your app's symbols** on, leave **Manage version and build number** off, **Automatically manage signing**, **Upload**). If Archive fails for a missing provisioning profile, use the Actions workflow above. Do not run the workflow after a successful Xcode upload.

---

## 2. App Privacy (App Store Connect → App Privacy)

These answers were checked on 2026-12-24 against the **signed 2.0 (15) IPA** (`FTCTeamHub-app-store-5`, the latest signed upload): every bundled `PrivacyInfo.xcprivacy` was parsed. The app target manifest and the SDK pins (Firebase 12.6.0, GoogleSignIn 9.0.0, MLX 0.31.6 / MLXLM 2.31.3) are unchanged in 2.0 (16), and no app source changed the collected data types.

- **App manifest** (`Payload/FTCTeamHub.app/PrivacyInfo.xcprivacy`): Name, Email Address, User ID, Other Financial Info, Emails or Text Messages, Other User Content — all linked to the user, App Functionality, not tracking.
- **GoogleSignIn 9.0.0** manifest: Name, Email Address, Phone Number, Other Data Types, Coarse Location, User ID, Device ID, Other Usage Data — all linked; purposes per the table below.
- **FirebaseAuth 12.6.0** manifest: User ID (linked, App Functionality) and Other Diagnostic Data (not linked, Analytics).
- **Firestore** manifests (`FirebaseFirestore`, `FirebaseFirestoreInternal`): Other Diagnostic Data (not linked, Analytics).
- No other bundle declares collected data types. No tracking domains, no advertising or analytics SDK, no App Tracking Transparency.

### Steps in App Store Connect

1. Open App Store Connect → your app → **App Privacy**.
2. Click **Get Started** (or **Edit** if answers already exist).
3. **"Do you or your third-party partners collect data from this app?"** → select **"Yes, we collect data from this app"** → **Next**.
4. Select these **12 data types** (under 8 categories) → **Save**:
   - **Contact Info:** Name, Email Address, Phone Number
   - **Financial Info:** Other Financial Info
   - **Location:** Coarse Location
   - **User Content:** Emails or Text Messages, Other User Content
   - **Identifiers:** User ID, Device ID
   - **Usage Data:** Other Usage Data
   - **Other Data:** Other Data Types
   - **Diagnostics:** Other Diagnostic Data
5. In the **Data Types** section, click each data type and answer its questions using Table A and Table B:
   - **Purposes:** the "Purposes to select" column.
   - **Linked to the user's identity?** **Yes** for every row in Table A; **No** for the row in Table B.
   - **Used for tracking?** **No** for every row.
6. Click **Save**. The Product Page Preview shows **no "Data Used to Track You" rows**, the Table A rows under **Data Linked to You**, and Table B under **Data Not Linked to You**.
7. Click **Publish** and confirm.
8. **Privacy Policy URL** (required on the same page): your public HTTPS copy of [`privacy-policy.md`](privacy-policy.md). **User Privacy Choices URL** is optional; leave it blank or use the Support URL.

### Table A — Data Linked to You (11 types)

| Category | Data type | Purposes to select | Linked to user? | Used for tracking? | Source / why |
|---|---|---|---|---|---|
| Contact Info | **Name** | App Functionality | Yes | No | App manifest; GoogleSignIn; FirebaseAuth display name |
| Contact Info | **Email Address** | App Functionality | Yes | No | App manifest; GoogleSignIn; sign-in, verification, invitations |
| Contact Info | **Phone Number** | App Functionality | Yes | No | **SDK-declared only** (GoogleSignIn manifest). The app has no phone feature |
| Financial Info | **Other Financial Info** | App Functionality | Yes | No | App manifest; coordinator-only budget, ledger and purchase records |
| Location | **Coarse Location** | App Functionality | Yes | No | **SDK-declared only** (GoogleSignIn manifest). The app uses no location |
| User Content | **Emails or Text Messages** | App Functionality | Yes | No | App manifest; team chat, announcements, message reports |
| User Content | **Other User Content** | App Functionality | Yes | No | App manifest; tasks, notes, scouting, robots, meetings, part plan, film markers. Film files and AI inputs stay on device |
| Identifiers | **User ID** | App Functionality, Analytics | Yes | No | App manifest; FirebaseAuth; GoogleSignIn (Analytics) |
| Identifiers | **Device ID** | Analytics | Yes | No | **SDK-declared only** (GoogleSignIn manifest). No IDFA or advertising identifier |
| Usage Data | **Other Usage Data** | Analytics | Yes | No | **SDK-declared only** (GoogleSignIn manifest) |
| Other Data | **Other Data Types** | App Functionality, Analytics | Yes | No | **SDK-declared only** (GoogleSignIn manifest) |

### Table B — Data Not Linked to You (1 type)

| Category | Data type | Purposes to select | Linked to user? | Used for tracking? | Source / why |
|---|---|---|---|---|---|
| Diagnostics | **Other Diagnostic Data** | Analytics | No | No | FirebaseAuth and Firestore manifests; SDK diagnostics only |

### Leave these OFF

Health & Fitness; Physical Address; Other Contact Info; Payment Info; Credit Info; Precise Location; Sensitive Info; Photos or Videos; Audio Data; Contacts; Browsing History; Search History; Purchases; Product Interaction; Advertising Data; Crash Data; Performance Data; Fitness; Environment Scanning; Hand & Body; Head. The app includes no analytics, crash-reporting, advertising or tracking SDK.

**Data Used to Track You: no data types.** Never mark a row "Used for tracking"; no App Tracking Transparency prompt is used.

Optional check: on a local 2.0 (16) archive, **Product → Archive → Generate Privacy Report** lists the same bundled manifests. If a future SDK update removes a GoogleSignIn row, update Tables A/B and the app's legal text together; never remove the six app-collected rows.

---

## 3. Age rating (App Information → Set Up Age Ratings)

App Store Connect uses Apple's updated rating system (**4+, 9+, 13+, 16+, 18+** on iOS 26 and later), with 2026 additions for Social Media, Shared Location and Dating and Relationships. Answer for the 2.0 (16) build as below.

1. Open **App Store Connect → your app → App Information → Age Ratings → Set Up Age Ratings**.
2. **First list (in-app controls and capabilities)** — select **only**:
   - **User-Generated Content: Yes** (teammates post chat messages, records, reports and AI reports)
   - **Messaging and Chat: Yes** (private Team Chat inside one workspace)
   - **No** for everything else: Parental Controls, Age Assurance, Unrestricted Web Access, Social Media, Social Media Disabled for Users Under 13, Shared Location, Advertising, Dating and Relationships (if shown in this list).
3. **Each section:**

| Section | Question | Exact answer | Why |
|---|---|---|---|
| Mature Themes | Profanity or Crude Humor | **Infrequent** | Teammates type their own chat text. The on-device `ContentSafety` filter blocks severe profanity, slurs, sexual content, threats and self-harm terms, and messages have Report/Block and coordinator removal, but mild language can still appear. |
| Mature Themes | Horror/Fear Themes | **None** | No horror content. |
| Mature Themes | Alcohol, Tobacco, or Drug Use or References | **None** | No such app content. |
| Mature Themes | Dating and Relationships | **No / None** | No dating, matching or romantic companion features. |
| Medical or Wellness | Medical or Treatment Information | **None** | No medical content. |
| Medical or Wellness | Health or Wellness Topics | **None** | No health or wellness content. |
| Sexuality or Nudity | Mature or Suggestive Themes | **None** | No such app content; the content filter blocks sexual text. |
| Sexuality or Nudity | Sexual Content or Nudity | **None** | Same. |
| Sexuality or Nudity | Graphic Sexual Content and Nudity | **None** | Same. |
| Violence | Cartoon or Fantasy Violence | **None** | No violent content. |
| Violence | Realistic Violence | **None** | No violent content; threats are filtered. |
| Violence | Prolonged Graphic or Sadistic Realistic Violence | **None** | Same. |
| Violence | Guns or Other Weapons | **None** | The app is a robotics team workspace. |
| Chance-Based Activities | Gambling | **No** | No real-money gambling. |
| Chance-Based Activities | Simulated Gambling | **None** | No simulated gambling. |
| Chance-Based Activities | Contests | **None** | The app displays public FTC match results; it runs no contests and gives no prizes. |
| Chance-Based Activities | Loot Boxes | **No** | No purchases or randomized items. |
| Capabilities (if asked separately) | Social Media | **No** | Chat is private to one invited team. There is no public feed, discovery, likes, comments or shares. |
| Capabilities (if asked separately) | Unrestricted Web Access | **No** | Legal and support documents are bundled in the app. No browser or web view is included; the FIRST profile link opens Safari outside the app. |
| Capabilities (if asked separately) | Shared Location | **No** | No location features or location permission. |
| In-App Controls | Parental Controls / Age Assurance | **No** | The app has no parental controls or age check. |

4. **Age Categories and Override:** the calculated rating is **9+** (User-Generated Content and Messaging and Chat are 4+; Infrequent profanity and crude humor is 9+). Choose **Override to Higher Age Rating → 13+**. Reason: the app's Terms of Use (the EULA) state "You must be at least 13 years old to create an account", and Apple requires an override when the EULA minimum age is higher than the calculated rating. Do **not** choose **Made for Kids** or the Kids Category.
5. **Age Suitability URL:** leave blank. Click **Save**.
6. **Expected result:** global rating **13+** on the new system (App Store Connect also shows the older-system and region-specific ratings). Do not answer lower than the table above; answer honestly if the app changes.

---

## 4. Pricing (Pricing and Availability)

- **Price: Free.** No in-app purchases, no subscriptions, no ads, no external purchase links. A Paid Apps Agreement is not needed.
- **Tax Category: keep the default App Store software.** Apple's help says to keep this category when no other category describes the app; the app sells nothing.
- **Steps:** App Store Connect → **Pricing and Availability** → **Price Schedule** → **Add Pricing** → **Base Country or Region: United States** → **Price: Free (0 USD)** → **Next** → keep the automatic prices → **Confirm**. If a Free price is already shown under Price Schedule, no change is needed.
- **In-App Purchases / Subscriptions:** none; do not add any.

---

## 5. Availability (Pricing and Availability)

- **App Availability: All Countries or Regions.** Steps: **Pricing and Availability → App Availability → Set Up Availability → All Countries or Regions → Next → Confirm**. This makes the app available in all 175 countries and regions, plus any new ones Apple adds. If availability is already set, open **Manage** and confirm it shows 175 countries or regions.
- **Distribution Methods: Public.** In **Pricing and Availability → Distribution Methods**, select **Public** (not Unlisted, not Private).
- **iPhone and iPad Apps on Apple Silicon Mac:** keep **Make this app available** ON (the default). The app supports iPhone and iPad, and the listing says the iPad app is offered on Apple silicon Macs as Designed for iPad. If you would rather not offer it on Macs until you test it there, deselect it; the setting applies to the whole app and can be changed later.
- **iPhone and iPad Apps on Apple Vision Pro:** compatible iPhone and iPad apps are listed on Apple Vision Pro **by default**. To keep the app off visionOS (it is not designed or tested for it), scroll to **Apple Vision Pro Availability** on the Pricing and Availability page, **deselect** **"Make this app available on Apple Vision Pro"**, and click **Save**.
- **Pre-order:** no.
- **Release option on the version 2.0 page:** choose **Manually release this version** so you control the release date after approval.

---

## 6. App Review Information (version 2.0 page)

App Store Connect → version **2.0** → **App Review Information** has three parts: **Contact Information**, **Sign-In Information** and **Notes**.

### Contact Information

- First name, last name, phone number (international format, for example `+1 555 010 0000`) and a monitored email address (for example `ftc36611@gmail.com`). Enter these only in App Store Connect. A wrong or unmonitored phone can delay review.

### Sign-In Information

- **Sign-in required: Yes** (the app requires an account before Team Access).
- **User name:** the **demo administrator** email address (for example `<admin-email>`).
- **Password:** the demo administrator password.
- App Store Connect has **one** username/password pair. Apple's help says: "Details for additional accounts should be included in the Notes field." Put the viewer account and the workspace code in **Notes**.

### Notes (limit: 4,000 bytes)

1. Paste the copy-paste block from [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md) section 4 (the short block; [`review-notes.md`](review-notes.md) is the detailed companion).
2. Replace every placeholder with the real values:
   - `<admin-email>` and `<admin-password>`: the coordinator account (same as Sign-In Information)
   - `<viewer-email>` and `<viewer-password>`: the Viewer account
   - `<workspace-code>`: the seeded workspace code
3. Check the length: Notes accepts up to **4,000 bytes** (not just 4,000 characters). The block with placeholders is about 2,900 bytes, so typical emails, 12–16 character passwords and a short workspace code leave more than 900 bytes free. If it goes over, shorten the "WHY" phrases, not the account details or the account-requirement explanation.
4. Leave **Attachment** empty unless you want to add a screen recording.

### Other answers on the version page

- **Export compliance:** the app uses only exempt encryption (HTTPS/TLS). `ITSAppUsesNonExemptEncryption = false` is in `Resources/Info.plist`; answer **No** to "Does your app use encryption?" (or the exempt-only option) if App Store Connect asks, and use the same answer if TestFlight shows **Missing Compliance**.
- **Content Rights:** if the form appears, the app shows public FTC event, match and team data from FTCScout (credited in the app and description) and links to the team's FIRST profile. It includes no third-party images, music or video. Answer that the app accesses third-party content and that you have the rights you need.

---

## 7. Create and seed the two review demo accounts

Goal: two working **email/password** accounts and one seeded workspace. Reviewers must be able to sign in with the administrator account to see everything, and with the Viewer account to confirm that finance is restricted.

**Before you start**

- Use the signed **TestFlight build 2.0 (16)** on your iPhone or iPad.
- Pick **two mailboxes you can read**. Gmail `+` aliases of your own account are ideal: for example `yourname+reviewadmin@gmail.com` and `yourname+reviewviewer@gmail.com`. Both arrive in your normal inbox, and Firebase treats them as different accounts. Do not use a student's email, your main personal account or another person's Apple ID.
- Create **two different passwords** (12–16 characters, letters and numbers, no spaces or leading/trailing spaces) and save them in a password manager. Never put them in this repository, chat, screenshots or issues.
- Choose a **workspace code**: 4–64 lowercase letters, numbers or hyphens (for example `review-wildcircuits-2026`). It is the team's document ID, so it must be unique; if it is taken the app shows "Choose a different workspace code". Use the same code in every step below.

### A. Create the administrator demo account (name: `Review Admin`)

1. Open TestFlight → **FTC Workspace** → install build **2.0 (16)** → open the app.
2. First launch: read the Privacy Policy and Terms of Use, then tap **Agree & Continue**.
3. On the sign-in screen tap **Continue with Email** → **Create an Account**.
4. Enter **Your name** `Review Admin`, **Email address** `<admin-email>`, **Password** `<admin-password>`. Tick the Terms of Use and Privacy Policy checkbox. Tap **Create Account**.
5. The **Verify your email** screen appears. Open the verification email in the inbox (check Spam/Promotions too) and tap the link. Return to the app and tap **I’ve Verified My Email**. If it is still pending, wait for the new email and tap the link again; **Send Verification Link** is available after 60 seconds.
6. After verification, the app opens **Team Access**.

### B. Create the workspace and seed sample records (as `Review Admin`)

1. On **Team Access**, select the **Create a Team** segment. Enter:
   - **Team name:** `Wild Circuits Reviewer Demo`
   - **FTC team number:** `36611`
   - **Workspace code:** `<workspace-code>`
   - Tap **Create Team**. The workspace opens.
2. Add sample records through the app. Use only sample text; no real student data. These are enough for review:

| Record | Path in the app | Suggested sample entry |
|---|---|---|
| Task | **Hub → Work** (Tasks segment) → **Add Task** | Title `Replace intake rollers before League Meet 1`; Status `To Do`; Priority `High`; Subsystem or category `Intake`; turn on **Due date** and pick a date; Details `Sample task for App Review.` → **Save**. |
| Notebook entry | **Hub → Work** → **Notebook** segment → **Add Notebook Entry** | Keep Entry type `Engineering decision`; type `Subsystem: Intake` / `Decision: 4:1 gear ratio` (or tap **Insert Template**) → **Save**. |
| Inventory part | **Hub → Pit → Parts Inventory → Add Part** | Name `goBILDA 5203 Series Yellow Jacket Motor`; Location `Build room shelf A`; set **Quantity** to `4` → **Save**. |
| Robot issue | **Hub → Pit → Robot Issues → Report an Issue** | Title `Sample: intake roller slipping`; What happened? `Sample issue for App Review.`; choose a Subsystem and Severity → **Save**. |
| Meeting | **Hub → Meetings & Minutes → New meeting** | Title `Sample build meeting`; Agenda `Review intake and budget.`; Minutes — What happened? `Approved the sample motor order.` → **Save**. |
| Budget category | **Hub → Finance & Budget** → **Set a budget** (or **Add budget category**) | Name `Parts & Materials`; Planned amount (USD) `500`; keep the current season → **Save**. |
| Expense | **Hub → Finance & Budget** → top-right **+** (Add finance record) → **Record expense** | Amount (USD) `120.00`; Status `Approved` (or `Paid` with Already paid `120.00`); Budget category `Parts & Materials`; Vendor `goBILDA`; Purpose `Sample order: motors` → **Save**. |
| Chat message | **Hub → Team Chat** | Type `Welcome to the reviewer demo workspace.` and tap the send arrow (Send Message). |
| Scouting report (optional) | **Events** tab → open an event with a schedule → **Scout** tab → **New Match Report** | Pick a match and a team, enter a few fields → **Save**. Needs public FTCScout data; skip it if no schedule loads. |

3. Stay signed in as `Review Admin` for the checks in step D. **Hub → Finance & Budget** shows the category and the $120 expense; **Hub** shows **Finance & Budget**, **Procurement** and **Message Reports**.

### C. Invite the second (Viewer) account

1. As `Review Admin`: **Hub → Invite a Teammate**.
2. Enter **Email address** `<viewer-email>`. Select **Viewer** in the role list (Member, Scout, Viewer, Mentor, Coach are single-line rows).
3. Tap **Create Invitation**. The Invitation ready card shows the workspace code and the invite link (`ftcteamhub://join?code=<workspace-code>`). The app does **not** send email — the viewer email must be the exact address typed here. Tap **Done**.

### D. Create the Viewer demo account, join, and check the restrictions

1. Sign out: **Hub → Settings → Sign Out**, then confirm **Sign Out**.
2. On the sign-in screen tap **Continue with Email** → **Create an Account**. Enter **Your name** `Review Viewer`, **Email address** `<viewer-email>`, **Password** `<viewer-password>`, tick the agreement → **Create Account** → verify the email as in step A5.
3. On **Team Access**, select **Join a Team**. Enter the workspace code `<workspace-code>` → **Accept Invitation**. The demo workspace opens with role **Viewer**.
4. Confirm the restrictions:
   - **Hub** does not show **Finance & Budget**, **Procurement** or **Message Reports**.
   - **Hub → Operations Overview** shows the restricted-finance message ("Finance, budget and purchase records are limited to coordinators…") instead of totals.
   - Saving changes is disabled for the Viewer role (for example, the **Save** button in a task editor stays disabled).
5. Confirm chat safety: **Hub → Team Chat** → on the administrator's message tap **Report** (or long-press → **Report Message**) and submit a reason. Then sign out, sign in as `Review Admin`, open **Hub → Message Reports** and confirm the report is listed; a coordinator can add a review note and remove the reported message. If you remove the welcome message, send a new message from the administrator so the viewer still has one to report.
6. The demo workspace now appears under **Team Access** for both accounts. Leave the Viewer invitation accepted.

### E. Enter the credentials in App Store Connect

1. App Store Connect → version **2.0** → **App Review Information**.
2. **Sign-in required: Yes**; **User name** `<admin-email>`; **Password** `<admin-password>`.
3. **Notes:** paste the section 4 block with `<viewer-email>`, `<viewer-password>` and `<workspace-code>` filled in (under 4,000 bytes).
4. Save. Keep a copy of both accounts and the workspace code in your password manager, not in the repository.
5. **Keep both accounts and the workspace active until App Review finishes.** Do not delete them, revoke the viewer, or change the passwords after you submit.

### F. Final rehearsal (do this before you submit)

1. Sign out and sign in with the exact values in **Sign-In Information** (`Review Admin`). Confirm the workspace opens, **Finance & Budget** shows the $120 expense, and no verification screen appears.
2. Sign out and sign in with `<viewer-email>` / `<viewer-password>`. Confirm the workspace is listed, finance is restricted, and Team Chat shows Report and Block on the administrator's message.
3. Sign back in as `Review Admin` so the demo workspace is left in the coordinator view.

---

## 8. Final order and checklist

Steps 1 and 2 are the remaining blockers outside App Store Connect. Finish them before you submit.

1. **Hosted legal pages and Apple sign-in (blockers):** (a) use the two public links that already returned HTTP 200 on 2026-12-24: Privacy Policy URL `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/privacy-policy.md` and Support URL `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/support.md` (the app itself uses the bundled copies); (b) finish runbook step 4: save the Firebase Apple provider fields in `wild-circuits-team-hub` (Services ID, Team ID, Key ID, private key, return URL), then confirm **Sign in with Apple** works on build 2.0 (16). The review notes tell the reviewer that Apple sign-in is on the sign-in screen.
2. **Demo accounts:** create and seed both accounts and the workspace (section 7), then rehearse them with the values you will submit.
3. **Build 2.0 (16):** upload with GitHub Actions run 6 (section 1) or Xcode, not both. Confirm TestFlight shows **2.0 (16)** and answer **Missing Compliance** if shown (exempt encryption only).
4. **Screenshots:** on the version 2.0 page, upload the ten images per set in filename order from `docs/app-store/screenshots/`: `iphone-medium/` (6.3-inch, required), `ipad/` (13-inch, required) and `iphone/` (6.9-inch, optional). Apple may show the sets in any order; assign each file to the matching display size.
5. **App Information:** name `FTC Workspace`, subtitle `Robotics team command center`, primary category **Productivity** (secondary **Education** optional), copyright `© 2026 Aabheer Singh`, **Privacy Policy URL** and **Support URL** (the hosted copies from step 1). Do not tick macOS.
6. **Version 2.0 metadata:** promotional text, description, keywords and support URL from [`app-store-listing.md`](app-store-listing.md); select build **2.0 (16)**; release option **Manually release this version**. If App Store Connect shows **What's New in This Version**, enter: `First public release of Team Hub 2.0: match-day tools, scouting, engineering notebook, team chat, robot readiness, parts catalog and coordinator-only finance. Free, with no ads or tracking.`
7. **Age rating:** section 3 (calculated 9+, override to **13+**, not Made for Kids).
8. **App Privacy:** section 2 (12 data types; 11 linked, 1 not linked; no tracking) → **Publish**.
9. **Pricing:** section 4 (Free).
10. **Availability:** section 5 (All Countries or Regions; Public; Apple silicon Mac on; Apple Vision Pro off by deselecting **Make this app available on Apple Vision Pro** and saving).
11. **App Review Information:** section 6 and the credentials from section 7 (admin in Sign-In Information; viewer + workspace code in Notes; Notes under 4,000 bytes; contact details filled in).
12. **Export compliance:** exempt encryption only.
13. **Submit:** App Store Connect → version 2.0 → **Add for Review** → **Submit to App Review**. After approval, release the version manually.
