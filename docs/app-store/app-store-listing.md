# App Store Connect Listing Draft — Team Hub

This is a draft for iOS / App Store Connect submission (iPhone, iPad, and Apple silicon Macs as Designed for iPad). Verify every field against the final signed 2.0 build before submitting.

## App information

| Field | Draft value |
|---|---|
| App name (30 characters max) | `FTC Workspace` |
| Platform | iOS only (do not tick macOS; the iPad app runs on Apple silicon Macs as Designed for iPad) |
| Subtitle (30 characters max) | `Robotics team command center` |
| Bundle ID | `com.wildcircuits36611.teamhub` |
| Version / build | `2.0` (16) on `main`; build 2.0 (15) is the latest uploaded build; build 16 is archived and uploaded in Xcode on the Mac only (GitHub Actions is not used; do not start run 6). See [`publish-2.0-mac.md`](publish-2.0-mac.md) |
| Primary category | Productivity |
| Secondary category | Education (optional) |
| Price | Free |
| In-app purchases | None |
| Ads | None |
| Tracking | None |
| Minimum iOS | 17.0 |
| Devices | iPhone and iPad (universal); also offered on Apple silicon Macs as Designed for iPad |
| Sign-in required | Yes for the team workspace; public FTC data is supporting context inside a workspace and there is no anonymous standalone section. Demo account needed for App Review |
| Privacy Policy URL (App Store Connect only) | Host `docs/app-store/privacy-policy.md` at a public HTTPS URL before submission; the app never opens it |
| Terms of Use URL | In-app only, bundled in the app. Optional public copy: host `docs/app-store/terms-of-use.md` |
| Support URL (version 2.0 page) | Host `docs/app-store/support.md` at a public HTTPS URL before submission |
| Marketing URL (optional) | Leave blank unless a public site exists |
| Copyright (version 2.0 page) | `2026 Aabheer Singh` (Apple adds the © symbol) |

All in-app legal and support content is local: `Shared/AppLinks.swift` defines the bundled resource names (`legal-privacy-policy`, `legal-terms-of-use`, `legal-support`) and `CONTACT_EMAIL = "ftc36611@gmail.com"`. `Shared/LegalViews.swift` renders the bundled Markdown inside the app and contact rows open Mail to `ftc36611@gmail.com`. The app contains no `github.com` link and no external legal URL. App Store Connect still requires a public Privacy Policy URL and Support URL; host the copies in `docs/app-store/` before submission and paste those URLs only into App Store Connect (see root `APP_STORE_SUBMISSION_GUIDE.md`).

## Promotional text (170 characters max)

> Match-day briefings, scouting, engineering records, team chat, robot readiness and coordinator-only finance in one native workspace for FTC teams.

## Description (copy-paste plain text)

Paste this block into the App Store Connect **Description** field. App Store Connect shows plain text only, so this block has no asterisks or backticks. It is 2758 characters (limit 4,000).

```text
Team Hub gives a FIRST Tech Challenge team one shared native workspace for the whole season.

Match day and scouting
- Event schedules, results, rankings and a compact match-day brief.
- Team lookup, personal watchlists and an alliance shortlist with saved order history.
- Scouting reports that keep independent observations separate and support CSV export.

Engineering and build
- Tasks, engineering notes, robot readiness checks, robot issues and repair links.
- Practice trials, scrimmages, meetings, part plans and robot revision records.
- Battery logs, inventory QR labels, CAD references and a sprint board.

Team collaboration
- Email-bound invitations with a shareable invite link (ftcteamhub://join?code=...) and workspace code. The app does not send email. Any verified account can create a private team workspace and become its first administrator.
- Roles for Administrator, Mentor, Coach, Member, Scout and Viewer. Mentors and coaches are coordinators with finance, procurement and moderation access.
- Shared chat with message reporting, per-device blocking, announcements, team-lead message removal and role-based access.
- Team Handoff exports a workspace for backup or migration.

Operations for coordinators (administrators, coaches and mentors)
- Budget categories, ledger entries, approved commitments and partial payments.
- Purchase requests, part plans, meeting minutes and coordinator-only finance records.
- Parts catalog picker for goBILDA, REV Robotics, AndyMark and TETRIX parts with part numbers and estimated USD prices in Finance, Procurement and Part Plan.

Film and local assistant
- Import match film up to 250 MB per clip and keep clips on the device.
- On-device assistant for questions and supported film review. No cloud AI account is required. An optional local text model downloads on supported iPhones.

Built for privacy
- 100% free. No subscriptions, in-app purchases, ads, analytics or tracking, and we do not sell your data.
- Coordinator-only finance records stay out of non-coordinator devices.
- In-app account deletion with administrator handoff.
- In-app Privacy Policy and Terms of Use with a first-launch Agree gate and a Create Account agreement checkbox. Contact opens Mail to ftc36611@gmail.com.
- AI data disclosure before Local Assistant runs; camera frames for QR scanning stay on device.

Team Hub was made and created by Aabheer Singh of FTC Team 36611 Wild Circuits. Full credit for the app's concept, design and development goes to Aabheer Singh.

Sign in with Apple, Google or email. iOS 17 or later. Team Hub is an independent project for FTC teams and is not affiliated with, sponsored by, or endorsed by FIRST. FTCScout provides public competition data; verify official results with FIRST.
```

## Keywords (100 characters max)

`FTC,robotics,team,scouting,engineering,notebook,workspace,budget,inventory,competition`

## Screenshots

The `App Store screenshots` workflow (`UITests/AppStoreScreenshotTests.swift`) captures ten fixture-backed screens in filename order on three simulators. Workflow run `51435711687` (commit `c3f9b09`, Xcode 26.6, iOS 26.5) captured the reviewed images committed in `docs/app-store/screenshots/` on iPhone 17 Pro Max, iPhone 17 Pro and iPad Pro 13-inch (M5):

1. `01-home-dark` — Home with next match and quick actions.
2. `02-match-day-brief-dark` — Match Day Brief with a scouting assignment.
3. `03-hub-dark` — Hub workspace and invite action.
4. `04-invite-ready-dark` — Invitation ready card with workspace code.
5. `05-team-chat-dark` — Team Chat.
6. `06-scouting-light` — Match Draft scouting form.
7. `07-work-tasks-light` — Work tasks.
8. `08-team-access-light` — Team Access join/create with the legal consent footer.
9. `09-sign-in-legal-light` — Sign-in with Apple, Google and email buttons plus the legal consent footer.
10. `10-settings-about-light` — Settings with Legal & Support rows and the About Team Hub creator credit.

Required sets:

- **iPhone (required):** 6.3-inch Dynamic Island medium display (1206×2622 or 1179×2556), saved under `docs/app-store/screenshots/iphone-medium/`. Apple's screenshot specifications list this as the required iPhone display size.
- **iPhone (optional):** 6.9-inch large display (1320×2868, 1290×2796 or 1260×2736), saved under `docs/app-store/screenshots/iphone/`.
- **iPad (required while the app declares iPad support):** 13-inch display (2064×2752 or 2048×2732), saved under `docs/app-store/screenshots/ipad/`.

The 24 captures in `docs/screenshots/` are internal iPhone 17 Pro (1206×2622, iOS 26.2) evidence and are not the submission set. The workflow validates the exact pixel sizes and rejects any image that App Store Connect would not accept. The captures show the real app UI in the simulator with the labeled fixture workspace (`--ui-testing-workspace`, `--ui-testing-membership`); the fixture match is scheduled for tomorrow at 16:30 America/New_York (Dec 24, 2026 in these captures) with opponents #1234 Riverbots and #5678 Northside Nerds. No real student data is used. All 30 PNGs were visually reviewed; provenance is in [`screenshots/README.md`](screenshots/README.md). Re-run the workflow and replace all sets after any UI change.

## Age rating and content

- Exact answers for every question: [`app-store-connect-listing.md`](app-store-connect-listing.md) section 3.
- Select only **User-Generated Content** and **Messaging and Chat** under capabilities; Social Media, Unrestricted Web Access, Shared Location, Advertising and the rest are **No**.
- Calculated rating: **9+** (Infrequent profanity or crude humor in teammate chat; the app's ContentSafety filter blocks severe terms). Choose **Override to Higher Age Rating → 13+** because the Terms of Use require users to be 13 or older.
- Do not select the Kids Category or Made for Kids.
- No gambling, contests, loot boxes, medical info, unrestricted web browsing or in-app browser.

## Export compliance

- `ITSAppUsesNonExemptEncryption = false` is set in `Resources/Info.plist`.
- The app uses standard exempt encryption (HTTPS/TLS) through Apple and Firebase SDKs. Confirm this answer in App Store Connect when creating the version.
- If you later add non-exempt encryption, update the key and file the required export documentation.

## App Privacy answers

Use section 3 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md) for the exact App Privacy tables (12 data types: 11 linked to the user, 1 not linked, none used for tracking), including SDK-declared rows from FirebaseAuth, Firestore and GoogleSignIn. The tables were checked against every bundled privacy manifest in the signed 2.0 (15) IPA on 2026-12-24; [`app-store-connect-listing.md`](app-store-connect-listing.md) section 2 has the manifest inventory and the current click-by-click flow.

## App Review information

- Exact steps and the two demo accounts: [`app-store-connect-listing.md`](app-store-connect-listing.md) sections 6 and 7. Provide a working demo workspace and the credentials only in App Store Connect, never in this repository.
- App Store Connect has one username/password pair under **Sign-In Information**: use the demo administrator (coordinator) account. Put the Viewer account and the workspace code in **Notes** (limit 4,000 bytes). The copy-paste block is in section 4 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md); [`review-notes.md`](review-notes.md) is the detailed companion.
- The reviewer must be able to open the seeded workspace, sign in as the Viewer to confirm finance is restricted, and access Delete Account.
- Sign in with Apple must work in the signed build; attach the capability to the App ID and provisioning profile.
- Local Assistant and the optional local model (~290 MB download; at least 5 GB RAM and 700 MB free) are optional and need a supported physical iPhone; core review flows must work without them.
- Backend must be live and seeded before review.
