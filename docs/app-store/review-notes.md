# App Review Notes — Team Hub 2.0 (16)

**App Store name:** FTC Workspace · **Bundle ID:** `com.wildcircuits36611.teamhub` · **Version:** 2.0, build 2.0 (16)
**Where to paste:** App Store Connect → version 2.0 → **App Review Information → Notes** (limit **4,000 bytes**).

This file is the detailed companion to the short copy-paste block in section 4 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md); paste the block itself (under 4,000 bytes). The exact steps to create and seed the two demo accounts are in [`app-store-connect-listing.md`](app-store-connect-listing.md) section 7. Keep demo credentials only in App Store Connect and your password manager. Never put them in this repository, screenshots, chat or public issues.

## How App Store Connect takes the two accounts

App Store Connect has **one** username/password pair under **Sign-In Information** and a **Notes** field limited to **4,000 bytes**. Apple's help says: "Details for additional accounts should be included in the Notes field."

| App Store Connect field | Value |
|---|---|
| Sign-in required | Yes |
| User name | Demo administrator email (the coordinator account) |
| Password | Demo administrator password |
| Notes | The copy-paste block with the administrator pair, the Viewer pair and the workspace code filled in |
| Contact Information | Your first name, last name, a monitored phone number in international format, and a monitored email address |

Put the administrator credentials in Sign-In Information and the Viewer credentials and workspace code in Notes. The reviewer needs the Viewer login to check restricted finance.

## Demo credentials guidance

Real demo credentials are intentionally not stored in this repository. Create them before submitting:

- **Demo administrator account (`Review Admin`):** verified email/password account in Firebase Authentication, created in the signed TestFlight app (Continue with Email → Create an Account → verify the email link). It becomes the first administrator of the demo workspace and sees Operations, Finance & Budget, Procurement and Message Reports.
- **Demo Viewer account (`Review Viewer`):** second verified email/password account, invited to the workspace with the **Viewer** role and accepted through Team Access → Join a Team with the workspace code.
- **Demo workspace:** `Wild Circuits Reviewer Demo`, FTC team number `36611`, with a unique code (for example `review-wildcircuits-2026`), seeded with sample tasks, a notebook entry, inventory, a robot issue, a meeting, a budget category with one expense, a chat message and (optionally) a scouting report. No real student data is used.
- **Mailboxes:** use Gmail `+` aliases of an account you own (for example `yourname+reviewadmin@gmail.com` and `yourname+reviewviewer@gmail.com`) and two different passwords. Do not use a student's email or another person's Apple ID.
- Keep both accounts and the workspace active until review finishes. Do not delete them, revoke the Viewer or change the passwords after submitting.
- Never commit passwords, verification links, service-account JSON or `.p8` keys. `.env` and signing material are listed in `.gitignore`.

## Reviewer access

- Sign-in is required before Team Access. Email/password sign-in is enabled for the demo accounts; the demo emails, passwords and workspace code are provided only in App Store Connect.
- The app is a private team workspace; there is no anonymous or public section. Public FTC event, match and team data from FTCScout is supporting context inside a workspace.
- The demo workspace is pre-seeded with sample records. Sign in with the administrator pair for the full coordinator view, and with the Viewer pair to check the restricted-finance view. The Viewer's Hub has no Finance & Budget, Procurement or Message Reports rows; Hub → Operations Overview shows the restricted-finance message.

## What to test

1. **First launch, legal documents and About:** Before the app opens, a consent gate asks the user to agree to the Privacy Policy and Terms of Use. Both open inside the app from bundled Markdown; no browser is used. The sign-in screen shows "By continuing, you agree to our Terms of Use and Privacy Policy." below the Email, Sign in with Apple and Google buttons. Hub → Settings → Legal & Support opens the same documents, and Support / Contact Us and Report an App Issue open Mail addressed to ftc36611@gmail.com. Settings → About Team Hub shows the creator credit: "Made and created by Aabheer Singh", "FTC Team 36611 · Wild Circuits" and "© 2026 Aabheer Singh. All rights reserved."
2. **Sign in:** Sign in with Apple, Google and email/password are available. Email/password accounts must verify their email before Team Access opens. Create an Account asks for "Your name" and requires ticking the agreement to the Terms of Use and Privacy Policy before the button is enabled.
3. **Workspace access:** Team Access lists the seeded workspace. Create a Team and Join a Team (email-bound invitation with the workspace code) are on the same screen. Hub → Invite a Teammate shows the invite link (`ftcteamhub://join?code=…`) and code. The app does not send email.
4. **Roles, finance privacy and parts catalog:** Administrators, coaches and mentors are coordinators. The administrator sees Finance & Budget, Procurement and Message Reports in Hub. The Viewer account has no Finance & Budget row, Operations Overview shows the restricted-finance message, and finance records cannot be read. Invite roles are single-line rows: Member, Scout, Viewer, Mentor, Coach. Finance & Budget, Procurement and Part Plan include "Choose from parts catalog" (goBILDA, REV Robotics, AndyMark, TETRIX) with estimated USD prices that fill the form.
5. **Match day and scouting:** Home shows the match-day brief; Events, Scout and Teams show public FTCScout data and scouting forms. Network data comes from FTCScout.
6. **Engineering and team:** Hub → Work, Pit, Operations, Meetings & Minutes and Team Chat show tasks, notebook entries, readiness, robot issues, inventory, meetings and chat. Every chat message from another teammate has Report and Block buttons (also in the context menu). Blocked messages are hidden on that device and can be unblocked in Team Chat → Blocked Teammates. Coordinators can open Message Reports, add a review note and remove a reported message for the whole workspace.
7. **Account deletion:** Hub → Settings → Delete Account. Use a fresh disposable account, not the demo accounts (for example, sign in with Sign in with Apple first to create one). A fresh account with no team shows reauthentication, Type DELETE to confirm, and Delete Account Permanently. An account that is the only administrator of a team with another active member also shows the Ownership handoff picker before deletion.
8. **Local Assistant and AI disclosure:** Local Assistant shows a first-time AI Data Disclosure and requires "I Agree" before any answer, film review or optional model download. Processing stays on device with Apple Foundation Models or an optional local MLX model (Qwen2.5 0.5B 4-bit; about 290 MB download, at least 5 GB RAM and 700 MB free space, supported physical iPhones only). Model files download over HTTPS from Hugging Face (`huggingface.co`); prompts, team facts and film frames are not sent to Hugging Face or any cloud AI service. Every AI answer has a Report button, and team-fact lookups work without a model. Do not fail review if the optional download is skipped.
9. **Camera:** Camera access is requested only for inventory QR scanning (Hub → Pit → Parts Inventory → Scan Part QR Code). Frames are processed on device and are not stored or uploaded. Manual part lookup works if access is denied.
10. **Offline handling:** First sign-in and team sync need internet. Restored members can reopen cached non-finance workspace data offline; coordinator finance requires an online role check. Offline and failed requests show a message and a retry path.

## Important notes

- The app is an independent FTC team workspace. It is not affiliated with, sponsored by or endorsed by FIRST. FTCScout provides public competition data; verify official results with FIRST.
- Account requirement: Team Hub's core features are private team workspaces whose records are restricted to invited members by Firestore role rules. Public FTC data is supporting context inside a workspace; there is no anonymous or public section, so a verified account is required before Team Access.
- 100% free: no ads, in-app purchases, subscriptions or tracking. No external purchase links. No App Tracking Transparency prompt.
- Film files stay on the device; the app does not upload them.
- Optional AI features (Local Assistant and film review) need Apple Intelligence on a supported device or the optional local model; the app is fully usable without them.
- Sign in with Apple requires the signed entitlement; it does not work in an unsigned build.
- Account deletion removes the Firebase Authentication account, membership index, personal watchlists and local workspaces. Shared team records remain with the team as described in the Privacy Policy and Terms of Use.

## Contact

In the app, Support / Contact Us and Report an App Issue open Mail to ftc36611@gmail.com. Host `support.md` for the App Store Connect Support URL as well. Enter the review contact name, email and phone only in App Store Connect before submission; do not commit them here.
