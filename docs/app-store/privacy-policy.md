# Privacy Policy — Team Hub

**Effective date:** December 16, 2026
**App:** Team Hub (FTC team workspace), version 2.0
**Operator:** Wild Circuits FTC Team 36611, a community robotics team project

**Public URL:** `https://github.com/absingh-code/ftc-engineering-portfolio/blob/main/docs/app-store/privacy-policy.md`

Team Hub is an independent team workspace app for FIRST Tech Challenge teams. It is not affiliated with, sponsored by, or endorsed by FIRST or its partners. This policy explains what data the app processes, why, and what choices you have.

## 1. Data we collect

### Account and membership data

- **Name and display name** from your sign-in provider, profile, or team roster.
- **Email address** from your sign-in provider (including an Apple private relay address) or email account, and email addresses entered by team administrators to invite teammates.
- **Phone number** if you choose to verify and link a phone number to your account.
- **User ID** (Firebase Authentication UID), sign-in provider, team membership role, active status, and workspace membership index.
- **Workspace details** such as team name, workspace code, invitations, and administrator handoff records.

### Team content

When you or your teammates use a workspace, the app stores the content you enter in Firebase Firestore so the team can sync it across devices: chat messages and announcements, message reports, tasks, engineering notes, scouting reports, robot and readiness records, issue and repair histories, practice trials, scrimmage and meeting records, part plans, robot revision and CAD references, budgets, ledger entries and purchase records. The app also stores authorship identifiers (your Firebase UID) and revision timestamps for synchronization and audit history.

**Film files stay on your device.** Match film you import for review is saved in the app's local storage and is not uploaded to our servers by the app. Film markers and notes you save in the workspace sync with the team. If you use the export or share features, you choose where the data goes.

**Local Assistant is on device.** Questions and selected facts you provide to the on-device assistant are processed on your device. They are not sent to us or to a cloud AI service. If you choose the optional MLX model, the app downloads open model files from Hugging Face over HTTPS; your questions and workspace data are not sent to Hugging Face. Apple Foundation Models processing is performed on supported devices by Apple's on-device frameworks.

### Public FTC data

The app requests public team, event, match and ranking data from FTCScout. Those requests include team numbers, event codes, or season identifiers, and may include your IP address in the normal way any internet request does. We do not send your account email or team records with these requests.

### Diagnostics and device data

The app does not include advertising, analytics, or crash-reporting SDKs. Apple may collect crash or diagnostic information if you choose to share it in iOS settings. The app uses local device storage for offline workspaces, cached public data, preferences, and the optional local model. API and database access is protected by Firebase security rules; finance records are readable only by team administrators and mentors.

## 2. How we use data

We use the data only to:

- authenticate you and manage team membership, roles, invitations, and account deletion;
- sync and display your team's shared workspace across devices;
- enforce role permissions, including coordinator-only finance records;
- provide public competition and scouting features;
- maintain security, prevent abuse, and debug sync or integrity failures;
- comply with legal obligations where required.

We do **not** sell your data. We do **not** use it for advertising or cross-app tracking. We do **not** use cloud AI services to process your content.

## 3. How data is shared

- **Your team:** active members of your workspace can see team content according to their role. Administrators and mentors can see finance records; other roles cannot. Team administrators can see roster and invitation records.
- **Service providers:** Firebase Authentication, Cloud Firestore, Google Sign-In and Sign in with Apple provide authentication and data storage. FTCScout provides public FTC data. Hugging Face hosts optional local model files. These providers process data to provide their services under their own terms and privacy policies.
- **Legal and safety:** We may disclose data if required by law or to protect the safety and rights of team members.

## 4. Retention and deletion

You can delete your account in the app from **Settings → Delete Account**. Deletion requires recent reauthentication and, when you are the only active administrator, a handoff to another active teammate. The app deletes your Firebase Authentication account, membership index, personal watchlists for current memberships, your own invitation in teams you administer, and local workspaces for current memberships. Pending invitations are canceled for a team left with no administrator.

**What remains after account deletion:** Team-owned records, chat, reports, and history remain with the team so other members do not lose their work. Your inactive member document retains your display name, a role normalized to `member`, and no email address. Authorship references in team records remain as your Firebase UID. Pending invitations for a team that keeps an administrator remain and contain the invited email address. Local cleanup is retried from a durable journal if a removal fails. We do not automatically anonymize retained team history.

To request access, correction, export, or erasure of personal data that remains in a team workspace, contact us through the Support page. A team administrator can also transfer or remove team content. We will respond within a reasonable period and may need to verify your identity. Backup copies may persist for a limited period under our service providers' backup retention before being overwritten.

## 5. Security

We use Firebase Authentication, Firestore security rules, TLS for network traffic, role-based access controls, and device file protection for local snapshots. No method of transmission or storage is completely secure; report a concern through the Support page.

## 6. Children's privacy

Team Hub is intended for FIRST Tech Challenge team members, mentors, and volunteers. It is not directed to children under 13. If a team member under 13 uses the app, a parent, guardian, or team mentor must authorize and supervise that use. Do not use the app to submit personal information if you are under 13 without that consent.

## 7. International users

Our service providers may process data in countries other than yours. Where required, we rely on appropriate safeguards offered by those providers.

## 8. Changes and contact

We may update this policy when the app or legal requirements change. The effective date at the top will change, and material updates will be noted in the repository or app support page.

Questions or requests: use the **Support** page or open an issue at `https://github.com/absingh-code/ftc-engineering-portfolio/issues` titled "Privacy request" with **no personal data**, and ask for a private contact channel. Do not post personal data, account details, or student information in a public issue.
