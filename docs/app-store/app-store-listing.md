# App Store Connect Listing Draft — Team Hub

This is a draft for macOS / App Store Connect submission. Verify every field against the final signed 2.0 build before submitting.

## App information

| Field | Draft value |
|---|---|
| App name (30 characters max) | `Team Hub: FTC Workspace` |
| Subtitle (30 characters max) | `Robotics team command center` |
| Bundle ID | `com.wildcircuits36611.teamhub` |
| Version / build | `2.0 (11)` |
| Primary category | Productivity |
| Secondary category | Education (optional) |
| Price | Free |
| In-app purchases | None |
| Ads | None |
| Tracking | None |
| Minimum iOS | 17.0 |
| Devices | iPhone and iPad (universal) |
| Sign-in required | Yes; demo account needed for App Review |
| Privacy Policy URL | `https://github.com/absingh-code/ftc-engineering-portfolio/blob/main/docs/app-store/privacy-policy.md` |
| Support URL | `https://github.com/absingh-code/ftc-engineering-portfolio/blob/main/docs/app-store/support.md` |
| Marketing URL (optional) | `https://github.com/absingh-code/ftc-engineering-portfolio` |
| Copyright | `© 2026 Wild Circuits FTC Team 36611` |

These URLs are live and verified HTTP 200 (checked 2026-12-16) under `absingh-code/ftc-engineering-portfolio`. If the repository name changes, update the links in `Features/Team/TeamTabView.swift` (Settings), this file, `privacy-policy.md`, `support.md`, `README.md`/`index.html`, and the app's page links.

## Promotional text (170 characters max)

> Match-day briefings, scouting, engineering records, team chat, robot readiness and coordinator-only finance in one native workspace for FTC teams.

## Description draft

Team Hub gives a FIRST Tech Challenge team one shared native workspace for the whole season.

**Match day and scouting**
- Event schedules, results, rankings and a compact match-day brief.
- Team lookup, personal watchlists and an alliance shortlist with saved order history.
- Scouting reports that keep independent observations separate and support CSV export.

**Engineering and build**
- Tasks, engineering notes, robot readiness checks, robot issues and repair links.
- Practice trials, scrimmages, meetings, part plans and robot revision records.
- Battery logs, inventory QR labels, CAD references and a sprint board.

**Team collaboration**
- Email-bound invitations with workspace codes. Any verified account can create a private team workspace and become its first administrator.
- Shared chat with message reporting, per-device blocking, announcements, team-lead message removal and role-based access.
- Team Handoff exports a workspace for backup or migration.

**Operations for administrators and mentors**
- Budget categories, ledger entries, approved commitments and partial payments.
- Purchase requests, part plans, meeting minutes and coordinator-only finance records.

**Film and local assistant**
- Import match film up to 250 MB per clip and keep clips on the device.
- On-device assistant for questions and supported film review. No cloud AI account is required. An optional local text model downloads on supported iPhones.

**Built for privacy**
- No ads, analytics or tracking.
- Coordinator-only finance records stay out of non-coordinator devices.
- In-app account deletion with administrator handoff.

Sign in with Apple, Google or email. iOS 17 or later. Team Hub is an independent project for FTC teams and is not affiliated with, sponsored by, or endorsed by FIRST. FTCScout provides public competition data; verify official results with FIRST.

## Keywords (100 characters max)

`FTC,robotics,team,scouting,engineering,notebook,workspace,budget,inventory,competition`

## Screenshots plan

App Store screenshots must come from the signed 2.0 build and show the actual UI. The 17 screenshots in `docs/screenshots/` are 2.0 CI captures at 1206×2622 from one simulator (iPhone 17 Pro); they are internal build evidence, not a complete App Store set.

Capture at least:

1. Home / match-day brief (light and dark).
2. Scouting or teams watchlist.
3. Engineering / robot readiness or tasks.
4. Team chat or invitations.
5. Operations finance (coordinator view) and restricted view for a non-coordinator.
6. Settings or account deletion.
7. Required iPhone 6.9-inch/6.7-inch App Store size set.
8. Required iPad 13-inch set while the app declares iPad support.

Do not put personal data, real student emails, or unreviewed test accounts in screenshots.

## Age rating and content

- Complete Apple's current age-rating questionnaire.
- Do not select the Kids Category or Made for Kids.
- Expect at least a teen rating because the app includes private team chat and user-generated content, even with team moderation.
- No gambling, contests, loot boxes, medical info, or unrestricted web browsing.

## Export compliance

- `ITSAppUsesNonExemptEncryption = false` is set in `Resources/Info.plist`.
- The app uses standard exempt encryption (HTTPS/TLS) through Apple and Firebase SDKs. Confirm this answer in App Store Connect when creating the version.
- If you later add non-exempt encryption, update the key and file the required export documentation.

## App Privacy answers

Use the table in `docs/app-store/README.md` under "App Privacy answers draft". All listed data is linked to the user, used for App Functionality, and not used for tracking. Verify the Xcode privacy report after archiving.

## App Review information

- Provide a working demo workspace and reviewer account credentials in App Store Connect, not in this repository.
- The reviewer must be able to open a workspace with seeded records, switch to a non-coordinator role to see restricted finance, and access Delete Account.
- Sign in with Apple must work in the signed build; attach the capability to the App ID and provisioning profile.
- Note that Local Assistant model download is optional and needs about 290 MB and a physical supported iPhone; core review flows must work without it.
- Backend must be live and seeded before review. See `docs/app-store/review-notes.md`.
