# Publish Team Hub 2.0 — one checklist from here to live

**Updated:** 2026-12-24
**App:** Team Hub / App Store name `FTC Workspace`, version **2.0**, build **2.0 (16)**, bundle ID `com.wildcircuits36611.teamhub`
**This page:** the only checklist you need. Do the steps in order. Each step says what to do and why. The exact values are in this page; the table at the end points to the long reference pages.

## Where we are now (do not repeat these)

- Paid Apple Developer Program membership is active (Team ID `63A8R325TS`).
- App ID `com.wildcircuits36611.teamhub` has Sign in with Apple. Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key exist.
- The App Store Connect app record exists for `com.wildcircuits36611.teamhub` (builds 13, 14 and 15 uploaded). The App Store Connect Admin Team API key exists, and the four Apple secrets are set in GitHub.
- Builds **2.0 (13)**, **2.0 (14)** and **2.0 (15)** were built, signed and uploaded by GitHub Actions. Do not submit build 15 for version 2.0.
- The live Firebase backend `wild-circuits-team-hub` has Email/Password and Google sign-in, the 2026-12-24 security-pass Firestore rules and the index override.
- The app has its privacy manifest, `ITSAppUsesNonExemptEncryption = false`, bundled in-app legal documents and in-app account deletion.
- CI on the docs commit `bdfc06b` (app source `8a8623a`): the `firebase`, `ipa` and `simulator` jobs passed. `film-ipa` was cancelled in the GitHub queue; it does not block the release.
- 30 App Store screenshots (10 per device) are ready in `docs/app-store/screenshots/`.
- Listing text, App Privacy answers, age rating answers, review notes and demo-account steps are written and checked.

**Still to do: the 12 steps below.** Hands-on time is about 1.5 hours, plus waiting for the build (30–60 minutes) and for Apple review (usually 24–48 hours).

## Checklist

### Step 0 — Upload build 2.0 (16) (wait 30–60 min)

Run 6 of the **App Store signed release** workflow already started once. Its first attempt was cancelled by GitHub after 15 minutes in the queue with no steps run, so nothing was uploaded. This is a GitHub macOS runner capacity issue, not a code problem. A re-run (attempt 2) was started on 2026-12-24 at 20:11 UTC.

1. Open GitHub → **Actions** → **App Store signed release** → run **6**, or open https://github.com/absingh-code/ftc-APP-Abhi/actions/runs/51643609632.
2. If the run is green: open artifact **`FTCTeamHub-app-store-6`**. Check `release.txt` (uploaded to App Store Connect) and `upload.log` (`Upload succeeded.`). Go to Step 1.
3. If the job is cancelled again with **no steps**: open the run → **Re-run failed jobs**. Repeat until a runner picks it up. Earlier uploads also needed a retry. The build number stays 16 because it is still run 6.
4. If a step fails with an error: open the log and use the failure table in `submission-runbook.md` section 5. Secrets, signing and the app record are already known-good from builds 13–15.
5. Do **not** click **Run workflow** again. A new run is run 7, which builds **2.0 (17)** unless you type `16` in the build number box. Never upload build 16 twice; App Store Connect rejects the duplicate.
6. Wait 10–30 minutes. App Store Connect → **TestFlight** → iOS → **2.0 (16)**. If it shows **Missing Compliance**, answer the export question: exempt encryption only (the app sets `ITSAppUsesNonExemptEncryption = false`).

**Why:** Only a signed build can be submitted. Build 16 has the security-pass fixes; build 15 does not.

**Xcode instead?** Not recommended. Use it only if Actions cannot get a runner: follow the 7 steps in `submission-runbook.md` Option B (on a Mac: `xcodegen generate`, team `63A8R325TS`, scheme `FTCTeamHub`, **Any iOS Device (arm64)**, version `2.0` build `16`, **Product → Archive**, Organizer → **Distribute App → App Store Connect → Upload**). Use one path only, never both.

### Step 1 — Use these two public legal links (2 min)

Both pages are public and returned HTTP 200 in a signed-out check on 2026-12-24:

- **Privacy Policy URL:** `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/privacy-policy.md`
- **Support URL:** `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/support.md`

Open both in a private browser window to see what the reviewer sees. The app itself never opens these links; it shows bundled copies in **Settings → Legal & Support**.

**Why:** App Store Connect requires both URLs. Apple rejects under Guidelines 5.1.1 and 2.3 when the privacy policy link is dead, empty, or only inside the app.

### Step 2 — Save the Apple provider in Firebase (10 min)

Google sign-in is on the sign-in screen, so Apple requires Sign in with Apple too (Guideline 4.8). The app code, entitlement, App ID, Services ID and Sign in with Apple key are already done. Only the Firebase provider fields are left.

1. Open the Firebase console → project `wild-circuits-team-hub` → **Authentication** → **Sign-in method** → **Apple** → enable it.
2. Fill in:
   - **Services ID:** `com.wildcircuits36611.teamhub.web`
   - **Apple Team ID:** `63A8R325TS`
   - **Key ID** and **private key:** from the **Sign in with Apple key** (Apple Developer → Certificates, Identifiers & Profiles → Keys). This is not the App Store Connect API key.
   - **Return URL:** `https://wild-circuits-team-hub.firebaseapp.com/__/auth/handler` (the Firebase console shows the exact handler URL).
3. In the Apple Developer portal, confirm the Services ID `com.wildcircuits36611.teamhub.web` lists that same return URL, and that the App ID `com.wildcircuits36611.teamhub` has the **Sign in with Apple** capability enabled.
4. Save. Wait 2 minutes.
5. Test on build 2.0 (16) in TestFlight: open the sign-in screen → **Sign in with Apple** → finish → the app signs you in. Use an account you can delete afterward (not the demo admin).

**Why:** Apple checks that every third-party login option has an equivalent privacy-friendly option. An Apple sign-in button that fails is a rejection risk.

### Step 3 — Create and seed the two demo accounts (20 min, on build 16)

Use two Gmail `+` aliases that arrive in your own inbox (for example `yourname+reviewadmin@gmail.com` and `yourname+reviewviewer@gmail.com`). Use two different passwords (12–16 characters) and one workspace code (4–64 lowercase letters, numbers or hyphens, for example `review-wildcircuits-2026`). Keep all three in your password manager. Never put them in this repository, chat, screenshots or issues.

1. **Admin account:** TestFlight → install **FTC Workspace 2.0 (16)** → open → **Agree & Continue** → **Continue with Email** → **Create an Account** → Your name `Review Admin`, admin alias, password, tick the agreement → **Create Account** → open the email link → **I’ve Verified My Email**.
2. **Create the team:** **Team Access → Create a Team** → Team name `Wild Circuits Reviewer Demo`, FTC team number `36611`, workspace code → **Create Team**.
3. **Seed sample records** (paths and sample text; full field list in `app-store-connect-listing.md` section 7B):
   - **Hub → Work → Add Task:** `Replace intake rollers before League Meet 1`, Status `To Do`, Priority `High`, Subsystem `Intake`, turn on **Due date** → **Save**.
   - **Hub → Work → Notebook → Add Notebook Entry:** tap **Insert Template** or type `Subsystem: Intake` / `Decision: 4:1 gear ratio` → **Save**.
   - **Hub → Pit → Parts Inventory → Add Part:** `goBILDA 5203 Series Yellow Jacket Motor`, Location `Build room shelf A`, Quantity `4` → **Save**.
   - **Hub → Pit → Robot Issues → Report an Issue:** `Sample: intake roller slipping`, short text, pick Subsystem and Severity → **Save**.
   - **Hub → Meetings & Minutes → New meeting:** `Sample build meeting`, Agenda `Review intake and budget.`, What happened? `Approved the sample motor order.` → **Save**.
   - **Hub → Finance & Budget → Set a budget:** `Parts & Materials`, Planned amount `500` → **Save**. Then top-right **+ → Record expense:** Amount `120.00`, Status `Approved`, category `Parts & Materials`, Vendor `goBILDA`, Purpose `Sample order: motors` → **Save**.
   - **Hub → Team Chat:** send `Welcome to the reviewer demo workspace.`
   - Optional scouting report: **Events** → open an event with a schedule → **Scout → New Match Report** → pick a match and team → **Save**. Skip it if no schedule loads.
4. **Invite the Viewer:** **Hub → Invite a Teammate** → viewer alias → select **Viewer** → **Create Invitation** → **Done**. The app does not send email; the address must match exactly.
5. **Create the Viewer:** **Hub → Settings → Sign Out** → confirm → **Continue with Email → Create an Account** → Your name `Review Viewer`, viewer alias, password, tick the agreement → **Create Account** → verify the email → **Team Access → Join a Team** → workspace code → **Accept Invitation**.
6. **Check the Viewer restrictions:** Hub has **no Finance & Budget, Procurement or Message Reports** row. **Hub → Operations Overview** shows the restricted-finance notice instead of totals. Open a task; the **Save** button stays disabled. In **Hub → Team Chat**, tap **Report** on the admin’s message and submit a reason.
7. **Check coordinator tools:** sign out, sign in as `Review Admin` → **Hub → Message Reports** shows the report; add a review note. If you removed the message, send a new one so the Viewer still has one to report. Leave the app signed in as `Review Admin`.

**Why:** The reviewer must sign in (Guideline 2.1). A demo account that fails to sign in, an unverified email, or a wrong password is one of the most common rejection reasons. The Viewer account proves the finance restriction; the report proves chat moderation (Guideline 1.2).

### Step 4 — App Information (5 min)

App Store Connect → **Apps** → **FTC Workspace** → **App Information**.

| Field | Value |
|---|---|
| Name | `FTC Workspace` |
| Subtitle | `Robotics team command center` |
| Primary category | **Productivity** |
| Secondary category | **Education** (optional) |
| Content rights | The app shows public FTC event, match and team data from FTCScout (credited in the app and description) and links to the team's FIRST profile. Answer that the app uses third-party content and that you have the rights you need. |
| Age rating | Step 7 below |
| Privacy Policy URL | The Privacy Policy link from Step 1 |
| Copyright | `© 2026 Aabheer Singh` |

Platform stays **iOS only**. Do not tick macOS; the iPad app is offered on Apple silicon Macs as Designed for iPad. If you must check the app record fields: primary language **English (U.S.)**, bundle ID `com.wildcircuits36611.teamhub`, SKU `wildcircuits-teamhub-2`.

**Why:** Metadata must match the app (Guideline 2.3). The description already includes the "not affiliated with FIRST" disclaimer; keep it.

### Step 5 — Version 2.0 page: text, build, release (10 min)

App Store Connect → version **2.0** page. Copy the text from `docs/app-store/app-store-listing.md`:

- **Promotional text:** `Match-day briefings, scouting, engineering records, team chat, robot readiness and coordinator-only finance in one native workspace for FTC teams.`
- **Description:** the full description in `app-store-listing.md` (paste it exactly; keep the closing "not affiliated with FIRST" paragraph and the creator credit).
- **Keywords:** `FTC,robotics,team,scouting,engineering,notebook,workspace,budget,inventory,competition`
- **Support URL:** the Support link from Step 1. **Marketing URL:** leave blank.
- **Build:** click **Select a build** and choose **2.0 (16)**. Do not choose 2.0 (15).
- **What's New in This Version** (if the field is shown): `First public release of Team Hub 2.0: match-day tools, scouting, engineering notebook, team chat, robot readiness, parts catalog and coordinator-only finance. Free, with no ads or tracking.`
- **Release option:** **Manually release this version**.

**Why:** Selecting build 16 ties the listing to the checked build. Manual release lets you publish at a time you choose after Apple approves.

### Step 6 — Screenshots (10 min)

Upload the ten images of each set in filename order (`01-home-dark.png` first, `10-settings-about-light.png` last). Files are in `docs/app-store/screenshots/`:

| Slot in App Store Connect | Folder | Size | Needed? |
|---|---|---|---|
| iPhone 6.3-inch display | `iphone-medium/` | 1206 × 2622 | **Required** |
| iPad 13-inch display | `ipad/` | 2064 × 2752 | **Required** (the app supports iPad) |
| iPhone 6.9-inch display | `iphone/` | 1320 × 2868 | Optional (extra set) |

Drag all ten files of a set into its slot at once; App Store Connect keeps the filename order. Check that the first image is the Home screen. If App Store Connect names the slots slightly differently, match by pixel size.

**Why:** A missing required set, a wrong pixel size or a screenshot that does not match the app blocks submission (Guideline 2.3). Re-run the **App Store screenshots** workflow only if the app UI changes.

### Step 7 — Age rating (3 min)

**App Information → Age Ratings → Set Up Age Ratings**.

- In the first list (in-app controls and capabilities), select **only**:
  - **User-Generated Content: Yes**
  - **Messaging and Chat: Yes**
  - **No** for everything else: Parental Controls, Age Assurance, Unrestricted Web Access, Social Media, Social Media Disabled for Users Under 13, Shared Location, Advertising, Dating and Relationships (if shown).
- **Mature Themes → Profanity or Crude Humor: Infrequent** (teammates type chat text; the content filter blocks severe terms).
- Every other content question: **None** or **No**.
- Calculated rating is **9+**. Choose **Override to Higher Age Rating → 13+**, because the Terms of Use require users to be at least 13.
- Age Suitability URL: leave blank. Do **not** select **Made for Kids** or the Kids Category. Click **Save**.

The full question-by-question table is in `app-store-connect-listing.md` section 3.

**Why:** Apple requires the age rating to agree with your Terms of Use. The 13+ age rule in the Terms makes the 13+ override the correct answer.

### Step 8 — App Privacy (10 min)

App Store Connect → **App Privacy** → **Get Started** → **"Yes, we collect data from this app"** → **Next**.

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

Click **Save**. Check the preview: **Data Used to Track You** has no rows; 11 types appear under **Data Linked to You**; Other Diagnostic Data appears under **Data Not Linked to You**. Set the **Privacy Policy URL** from Step 1. Click **Publish** and confirm.

Phone Number, Coarse Location, Device ID, Other Usage Data and Other Data Types are declared by the GoogleSignIn SDK inside the app; keep them. The tables were checked against every privacy manifest in the signed 2.0 (15) IPA, and the app manifest did not change for build 16. Leave all other data types off.

**Why:** App Privacy must match the app's privacy manifest and the policy (Guidelines 5.1.1 and 2.3). Marking any type as tracking would add a requirement you do not have.

### Step 9 — Pricing and availability (5 min)

App Store Connect → **Pricing and Availability**:

- **Price:** **Free**. **Price Schedule → Add Pricing → Base Country or Region: United States → Price: Free (0 USD) → Next → Confirm**. If it already shows Free, leave it.
- **Tax Category:** keep the default **App Store software**. Add no in-app purchases or subscriptions.
- **Availability:** **App Availability → Set Up Availability → All Countries or Regions → Next → Confirm** (175 countries and regions).
- **Distribution Methods:** **Public**.
- **iPhone and iPad Apps on Apple Silicon Mac:** keep **Make this app available** ON.
- **Apple Vision Pro:** compatible iPhone and iPad apps are listed on Vision Pro by default. Scroll to **Apple Vision Pro Availability**, **deselect** **"Make this app available on Apple Vision Pro"**, and click **Save**.
- **Pre-order:** no.

**Why:** The app is free, has no purchases, and is not tested on Vision Pro. Turning Vision Pro off prevents buyers from opening an untested layout.

### Step 10 — App Review Information and Notes (10 min)

App Store Connect → version **2.0** page → **App Review Information**.

1. **Contact Information:** first name, last name, phone number with country code (for example `+1 555 010 0000`), and an email you check daily.
2. **Sign-In Information:** **Sign-in required: Yes**. **User name:** the `Review Admin` email. **Password:** the `Review Admin` password. App Store Connect has only one username/password pair, so the admin goes here.
3. **Notes:** open `APP_STORE_SUBMISSION_GUIDE.md` section 4, copy the block in the `text` fence (it starts "Team Hub (App Store name: FTC Workspace) is a free team workspace app..." and ends "Sign in with Apple and Google need real provider accounts and a network connection."), and replace these five placeholders:
   - `<admin-email>`, `<admin-password>`
   - `<viewer-email>`, `<viewer-password>`
   - `<workspace-code>`
4. Check the length: the block with placeholders is **2,917 bytes**; the Notes limit is **4,000 bytes** (bytes, not characters). With real emails, passwords and code it is usually about 3,000 bytes. If App Store Connect says it is too long, shorten words in the "WHY" lines; never remove the account details or the account-requirement paragraph.
5. **Attachment:** leave empty. **Export compliance:** exempt encryption only (HTTPS/TLS). If the form asks "Does your app use encryption?", choose the exempt-only answer.

Keep both demo accounts and the workspace active until review finishes. Do not change their passwords.

**Why:** The reviewer signs in with the values in this form. Most "could not sign in" rejections come from a wrong password, a wrong viewer email, or a missing workspace code in Notes.

### Step 11 — Rehearse on build 16 (15 min)

1. Install **2.0 (16)** from TestFlight on an iPhone and an iPad (iOS/iPadOS 17 or later). Open **Hub → Settings → About Team Hub**: it must show version **2.0**, build **16**.
2. Sign in with **Sign in with Apple** (from Step 2), Google, and email.
3. Sign in with the exact values in **Sign-In Information** (`Review Admin`). Check: no verification screen, the workspace opens, **Finance & Budget** shows the $120 sample expense.
4. Sign in with the Viewer values. Check: the workspace is listed, finance is restricted, **Save** is disabled in a task editor, and **Report** and **Block** show on the admin's chat message.
5. Test **Settings → Delete Account** with a disposable account you create yourself. Check that the reauthentication step and the sole-administrator handoff screen appear. Do not delete the demo accounts.
6. If any step fails, fix it before submitting. If the fix is outside the app (Firebase provider, data), rebuild nothing. If the app code must change, commit it, run the signed workflow as run 7 and use build 17 in the listing.

**Why:** The reviewer runs these same flows. A crash or a broken sign-in is a rejection under Guideline 2.1.

### Step 12 — Submit and release

1. On version **2.0**, check that no section shows a missing-item warning: screenshots, build **2.0 (16)**, age rating, App Privacy (published), pricing, availability, export compliance, App Review Information.
2. Click **Add for Review**, then **Submit to App Review**.
3. Watch your email and App Store Connect → **Resolution Center** every day. First review usually takes 24–48 hours, sometimes longer.
4. If Apple approves: the version stays waiting because you chose manual release. Click **Release This Version** (or schedule it). The app usually appears on the App Store within 1–24 hours.
5. If Apple asks a question or rejects: reply the same day in the Resolution Center. Give short facts and exact steps. Do not upload a new build unless Apple asks or the app itself needs a fix.

## Why this should not get rejected

| Common rejection reason | What already protects you | What you must confirm |
|---|---|---|
| **2.1 App completeness** — crash, dead end, login fails | CI tests pass (41 unit + 15 UI tests); backend is live; demo workspace is seeded; core flows work without optional AI | Build 16 installs; both demo sign-ins work; no dead buttons |
| **2.1 demo account fails** | Verified email/password accounts; Notes explain both roles | Rehearse the exact values; keep both accounts active; viewer + code in Notes |
| **2.3 Metadata / screenshots** | Listing text matches real features; 30 real simulator screenshots | Upload the right sizes; select build 16, not 15; keep the "not affiliated with FIRST" disclaimer; add no FIRST logos |
| **3.1.1 In-app purchases** | App is free; no purchases, subscriptions or external links | Add no in-app purchases |
| **4.8 Login services** | Sign in with Apple button is on the sign-in screen with the entitlement | Finish the Firebase Apple provider and test Apple sign-in on build 16 |
| **5.1.1 Privacy** | Manifest, policy and 12 App Privacy answers match | Publish App Privacy; open both URLs in a private window before submitting |
| **5.1.1(v) Account deletion** | In-app **Settings → Delete Account** with reauthentication and handoff | Test it with a disposable account |
| **1.2 User-generated content** | Private invited workspace, Terms with 13+ rule, Report/Block, coordinator removal, Contact link | Keep the moderation explanation in Notes; test the Report flow |
| **5.1.4 Kids** | App is not directed to children; not Made for Kids | Answer the age rating exactly as Step 7; do not pick Kids Category |
| **Export compliance** | `ITSAppUsesNonExemptEncryption = false`; exempt encryption only | Answer **Missing Compliance** if TestFlight asks |
| **5.1.1(ii) Account requirement** | Notes explain why an account is needed and that there is no anonymous or public section | Keep that paragraph in Notes |

## If Apple replies

- **Read the message twice.** Apple often names the exact guideline and asks for a video or more detail.
- **Reply in the Resolution Center, not by email.** Keep it short and polite. Example: "The demo accounts in App Review Information are active. Steps: ... A screen recording is attached."
- **Use the demo accounts only for review.** If Apple asks for a fresh recording, record both sign-ins: Review Admin, then Review Viewer showing the restricted finance screen.
- **Never change the demo passwords while a review is open.** If you must change one, update App Review Information in the same minute and tell Apple in the Resolution Center.
- **Fix the real cause, then resubmit.** A code fix needs a new signed build (run 7 = build 17); select the new build on version 2.0 and submit again.

## Do not do these

- Do not submit build 2.0 (15); it lacks the security-pass fixes.
- Do not use Actions and Xcode for the same build number; never upload build 16 twice.
- Do not start a new Actions run (run 7) unless run 6 cannot upload; if you must, type `16` in the build number box.
- Do not put real emails, passwords, phone numbers or the workspace code in this repository, issues, screenshots or chat.
- Do not delete the demo accounts, the demo workspace, or the Viewer membership until Apple finishes the review.
- Do not add ads, analytics, tracking, in-app purchases or an account-free public feed.

## Where the details live

| Need | Read |
|---|---|
| Exact answers for every listing field + full demo-account walkthrough | [`app-store-connect-listing.md`](app-store-connect-listing.md) |
| Copy-paste review notes block, full App Privacy tables, legal text | [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md) |
| Name, subtitle, description, keywords | [`app-store-listing.md`](app-store-listing.md) |
| Detailed test plan, Xcode fallback, failure table | [`submission-runbook.md`](submission-runbook.md) |
| Screenshot files and provenance | [`screenshots/README.md`](screenshots/README.md) |
