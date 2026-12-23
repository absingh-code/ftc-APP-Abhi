# App Review Notes Draft

Paste the final version into App Store Connect's **App Review Information → Notes** field. Keep demo credentials only in App Store Connect, never in the repository or screenshots.

## Before you paste these notes

App Review needs working credentials and a seeded workspace. Create the two accounts, invite the member account and add sample records before you submit; see section 7 of [`submission-runbook.md`](submission-runbook.md). Never put credentials in this repository, screenshots or public issues.

## Reviewer access

- Demo account email: `[FILL IN BEFORE SUBMISSION]`
- Demo account password: `[FILL IN BEFORE SUBMISSION]`
- Demo workspace code: `[FILL IN BEFORE SUBMISSION]`
- The demo workspace is pre-seeded with sample tasks, scouting reports, meeting records, part plan entries, inventory, and finance records. No real student data is included.
- If the demo account is an administrator, the finance screens are visible. To test the restricted view, use the second reviewer account: `[FILL IN]` / `[FILL IN]`.

## What to test

1. **Sign in**: Sign in with Apple, Google, and email/password are available. Sign in with Apple uses the system `SignInWithAppleButton`.
2. **Workspace access**: Open the seeded workspace from Team Access. Team creation and email-bound invitation acceptance are available under Team Access; an invitation requires the workspace code shown by the administrator.
3. **Roles and finance privacy**: The administrator/mentor (coordinator) account can open Operations and finance screens. The member or scout account sees a restricted-finance notice and cannot read finance records.
4. **Match day and scouting**: Home shows the match-day brief; Events, Teams, and Scout show public FTCScout data and scouting forms. Network data comes from FTCScout.
5. **Engineering and team**: Hub → Work/Pit/Operations shows tasks, notes, readiness, robot issues, inventory, meetings, and chat. Chat messages can be reported to team leads, and a member can block a teammate from the message menu (Blocked Teammates sheet in Team Chat). Team leads can review open reports, record a note, and remove a reported message for the whole workspace; removal also closes open reports for that message.
6. **Account deletion**: Settings → Delete Account shows the reauthentication and sole-administrator handoff flow.
7. **Local Assistant (optional)**: Runs on device. The MLX model download is optional and requires a physical supported iPhone. Team-fact lookups work without a model. Do not fail review if the optional model download is skipped.

## Important notes

- The app is an independent FTC team workspace. It is not affiliated with, sponsored by, or endorsed by FIRST.
- No ads, in-app purchases, subscriptions, or tracking. There are no external purchase links.
- Film files stay on the device; the app does not upload them.
- Film assistant features require iOS 26/27 and Apple Intelligence and are optional. The app is fully usable without them.
- Sign in with Apple requires the signed entitlement. It does not work in an unsigned build.
- The app requires an internet connection for first sign-in and team sync. Restored members can reopen cached non-finance data offline; coordinator finance requires an online role check.

## Contact

Use the support URL and issue tracker from the listing. For urgent review questions, `[FILL IN REVIEW CONTACT NAME, EMAIL, PHONE IN APP STORE CONNECT]`.
