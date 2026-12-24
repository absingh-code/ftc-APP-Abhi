# App Review Notes Draft

Paste the final version into App Store Connect's **App Review Information → Notes** field. The copy-paste block is in section 4 of the root [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md). Keep demo credentials only in App Store Connect, never in the repository, screenshots, or public issues.

## Demo credentials guidance

Real demo credentials are intentionally not stored in this repository. Before submitting, create and seed the reviewer accounts as described in the guide:

- **Demo administrator account:** Firebase Authentication email/password account with a verified email. Enter it in App Store Connect → **App Review Information → Sign-In Information**.
- **Demo member/viewer account:** second verified email/password account invited to the seeded workspace with the Viewer role, so the reviewer can test restricted finance access.
- **Demo workspace code:** enter it in App Store Connect with the demo credentials.
- Complete email verification for both accounts, seed sample tasks, inventory, scouting, meetings, and finance records, and keep both accounts active until review completes.
- Never commit passwords, verification links, service-account JSON, or `.p8` keys. `.env` and signing material are listed in `.gitignore`.

## Reviewer access

- Sign-in is required. Email/password sign-in is enabled for the reviewer demo accounts; the demo email, password, and workspace code are provided only in App Store Connect.
- The demo workspace is pre-seeded with sample tasks, scouting reports, meeting records, part plan entries, inventory, and finance records. No real student data is included.
- If the demo account is an administrator, the finance screens are visible. Use the second reviewer (viewer) account to test the restricted view.

## What to test

1. **First launch, legal documents and About**: Before the app opens, a consent gate asks the user to agree to the Privacy Policy and Terms of Use. Both documents open inside the app from bundled Markdown; no browser or GitHub page is used. The welcome screen shows "By continuing, you agree to our Terms of Use and Privacy Policy." directly below the Email, Sign in with Apple, and Google buttons, and both open in the same in-app reader. Hub → Settings → Legal & Support opens Privacy Policy and Terms of Use inside the app, and Support / Contact Us and Report an App Issue open Mail addressed to ftc36611@gmail.com. Settings → About Team Hub shows the full creator credit: "Made and created by Aabheer Singh", "FTC Team 36611 · Wild Circuits", and "© 2026 Aabheer Singh. All rights reserved."
2. **Sign in**: Sign in with Apple, Google, and email/password are available. Sign in with Apple uses the system `SignInWithAppleButton`. Email/password accounts must verify their email before Team Access opens. Email sign-up (Create an Account) asks for "Your name" and requires ticking agreement to the Terms of Use and Privacy Policy before the button is enabled; the name is saved to the profile instead of the old "Team member" default.
3. **Workspace access**: Open the seeded workspace from Team Access. Team creation and email-bound invitation acceptance are available under Team Access. The invite screen shows a link (`ftcteamhub://join?code=…`) and the workspace code for sharing; the app does not send email. The teammate opens the link or enters the code in Join a Team.
4. **Roles, parts catalog and finance privacy**: Administrators, coaches, and mentors are coordinators and can open Operations and finance screens. The member, scout, or viewer account sees a restricted-finance notice and cannot read finance records. The invite screen lists Member, Scout, Viewer, Mentor, and Coach as single-line rows. Finance & Budget, Procurement, and Part Plan include "Choose from parts catalog" (goBILDA, REV Robotics, AndyMark, TETRIX) with estimated USD prices that fill the form.
5. **Match day and scouting**: Home shows the match-day brief; Events, Teams, and Scout show public FTCScout data and scouting forms. Network data comes from FTCScout.
6. **Engineering and team**: Hub → Work/Pit/Operations shows tasks, notes, readiness, robot issues, inventory, meetings, and chat. Every chat message from another teammate has a visible **Report** and **Block** button, and the same actions are in the message context menu. Blocked messages are hidden on that device and can be unblocked from Team Chat → Blocked Teammates. Team leads can review open reports, record a note, and remove a reported message for the whole workspace; removal also closes open reports for that message.
7. **Account deletion**: Hub → Settings → Delete Account shows the reauthentication and sole-administrator handoff flow. Do not delete the reviewer demo accounts; use a disposable verified account to test deletion.
8. **Local Assistant and AI disclosure**: Local Assistant shows a first-time AI Data Disclosure and requires "I Agree" before any AI answer, film review, or optional model download. Processing runs on device with Apple Foundation Models or an optional local MLX model on supported physical iPhones. The optional MLX model downloads about 290 MB of open model files over HTTPS from Hugging Face (`huggingface.co`); prompts, team facts, and film frames are not sent to Hugging Face or a cloud AI service. Every AI answer and film observation has a visible Report button, and team-fact lookups work without a model. Do not fail review if the optional model download is skipped.
9. **Camera**: Camera access is requested only for inventory QR scanning (Hub → Pit → Scan Inventory). Frames are processed on device and are not stored or uploaded. Manual part-code lookup works if access is denied.
10. **Offline handling**: First sign-in and team sync need internet. Restored members can reopen cached non-finance workspace data offline for up to 12 hours after the last confirmed membership check. Offline and failed requests show a message and a retry path.

## Important notes

- The app is an independent FTC team workspace. It is not affiliated with, sponsored by, or endorsed by FIRST.
- Account requirement: Team Hub's core features are private team workspaces whose records are restricted to invited members by Firestore role rules. Public FTC event, team, and scouting data is supporting context inside a workspace; there is no anonymous standalone public section, so a verified account is required before Team Access.
- 100% free: no ads, in-app purchases, subscriptions, or tracking. There are no external purchase links. No App Tracking Transparency prompt is used.
- Film files stay on the device; the app does not upload them.
- Film assistant features require iOS 26/27 and Apple Intelligence and are optional. The app is fully usable without them.
- Sign in with Apple requires the signed entitlement. It does not work in an unsigned build.
- Account deletion removes the Firebase Authentication account, membership index, personal watchlists, and local workspaces. Shared team records remain with the team as described in the Privacy Policy and Terms of Use.

## Contact

In the app, Support / Contact Us and Report an App Issue open Mail to ftc36611@gmail.com. Host `support.md` for the App Store Connect Support URL as well. Enter the review contact name, email, and phone only in App Store Connect before submission; do not commit them here.
