# Privacy Policy — Team Hub

**Effective date:** December 24, 2026
**App:** Team Hub (FTC team workspace), version 2.0
**Operator and data controller:** Wild Circuits FTC Team 36611, a community robotics team project
**Creator:** Aabheer Singh (FTC Team 36611 Wild Circuits)
**Contact:** ftc36611@gmail.com

> **App Store Connect note:** App Store Connect needs a public HTTPS URL for the Privacy Policy. Host this text as a web page outside the app before submission; the URL is only for the listing and reviewer. The app itself never opens GitHub or a web page for legal documents — it shows the bundled copy from `Resources/legal-*.md` inside the app.


Team Hub is an independent team workspace app for FIRST Tech Challenge (FTC) teams, made and created by Aabheer Singh of FTC Team 36611 Wild Circuits. It is not affiliated with, sponsored by, or endorsed by FIRST or its partners. This policy explains what personal data the app processes, why, how it is shared, and the choices and rights you have. It applies to the app and to the public team workspace service that the app uses.

Team Hub is **100% free**. There are no paid features, subscriptions, in-app purchases, ads, or cross-app tracking. **We do not sell your personal information, and we do not share it for cross-context behavioral advertising.**

The app shows this policy inside the app from **Settings → Legal & Support**. On first launch, the app asks you to agree to this Privacy Policy and the Terms of Use before you can continue. When you create an account, you also confirm your agreement. You can read this policy at any time without leaving the app.

## 1. Data we collect

### Account and membership data

- **Name and display name.** You enter your name when you create an email account. Sign in with Apple or Google can provide your display name, or the app derives a display name from your email address. A generic "Team member" label is used only when no safe name is available. Your name is shown to teammates in the roster, chat, and authorship records.
- **Email address.** Required from your sign-in provider (including an Apple private relay address) or email/password sign-up. Team invitations are bound to the invited email address. If a team administrator invites someone, the app stores that invited email address in the team workspace.
- **User ID and authentication data.** A Firebase Authentication user ID (UID), sign-in provider type, team membership and role, active or inactive status, and a workspace membership index. Authentication tokens are kept in the iOS Keychain by the Firebase Authentication SDK. The app does not store passwords or tokens in UserDefaults.
- **Workspace details.** Team name, FTC team number, workspace code, invitations (invited email, role, active status, inviter UID, timestamps), membership promotions, and administrator handoff records.
- **We do not ask for or store your phone number, birthday, postal address, contacts, precise location, health data, or biometric data.** The app does not request microphone, photo library, location, contacts, or tracking permission. Camera access is used only for inventory QR scanning and is processed on device (see Section 4).

### Team content

When you or your teammates use a workspace, the app stores the content you enter in Google Cloud Firestore so the team can sync it across devices: chat messages and announcements, message reports, tasks, engineering notes, scouting reports, robot and readiness records, issue and repair histories, practice trials, scrimmage and meeting records, part plans, robot revision and CAD references, battery logs, budgets, ledger entries and purchase records, and saved team watchlists. The app also stores authorship identifiers (your Firebase UID), revision identifiers, and timestamps for synchronization, attribution, and audit history. Team administrators, coaches, and mentors can read finance records; other roles cannot.

### Film and local assistant

- **Film files stay on your device.** Match film you import for review is saved in the app's local storage and is not uploaded to our servers by the app. Film markers, notes, and scores you save in the workspace sync with the team. If you use an export or share feature, you choose where the data goes.
- **Local Assistant runs on your device.** Questions, selected team facts, and film frames you provide to Local Assistant are processed on your device. They are not sent to us or to a cloud AI service, are not used to train AI models, and are not stored on a cloud AI service. On supported devices and iOS versions, Apple Foundation Models processes requests on device using Apple Intelligence. If you choose the optional local MLX text model, the app downloads open model files over HTTPS from Hugging Face (`huggingface.co`). That download request sends only standard network information such as your IP address and device request headers; it does not include your questions, team facts, film frames, or images. After download, answers are generated on device and work offline.
- **AI data disclosure.** The first time you use Local Assistant or Local Film Review, the app shows an AI Data Disclosure and requires you to tap "I Agree" before any AI processing or optional model download starts. On-device inputs and outputs are checked by a content safety filter. If you report an AI answer, the report (surface name, selected reason, short excerpt, and timestamp) is stored only on your device and is removed when the account is deleted.

### Public FTC data

The app requests public team, event, match, and ranking data from FTCScout. Those requests contain team numbers, event codes, or season identifiers and include your IP address and standard device request headers in the normal way any internet request does. We do not send your account email, name, or team records with these requests.

### Diagnostics and device data

The app does not include advertising, analytics, or crash-reporting SDKs. Apple may collect crash or diagnostic information if you choose to share it with developers in iOS settings. Some bundled SDKs (Google Sign-In, Firebase Authentication, and Firestore) include vendor privacy manifests that declare "Analytics" as a purpose for SDK diagnostic or identifier data; those vendor declarations are reflected in the App Privacy answers in the submission guide. The app does not use them for behavioral analytics, advertising, or tracking. The app stores preferences, cached public data, offline workspace data, an invite code you opened, the last team you opened, and the optional local model on your device. Firebase Authentication and Firestore send standard service requests, including the Firebase user agent (device model, OS version, app bundle ID, and platform) and technical diagnostics, to operate authentication, database sync, and security.

### Third-party SDK disclosures

The app uses Firebase Authentication, Cloud Firestore, Google Sign-In, and Sign in with Apple. These SDKs include their own Apple privacy manifests. In particular:

- **Google Sign-In** can process your Google account name, email address, account identifiers, and profile information when you choose Google sign-in, under Google's privacy policy. Google's SDK manifest also lists categories such as phone number, coarse location, device identifiers, other usage data, and diagnostics for its own SDK behavior.
- **Firebase Authentication and Firestore** process your account credentials, user ID, email, display name, team content, and technical diagnostic data to provide sign-in, database sync, and security.
- **Sign in with Apple** processes your Apple ID authentication and, if you choose, a private relay email, under Apple's privacy policy. The app requests your name and email on first sign-in so it can identify you to your team and match invitations; you can use Apple's Hide My Email option.

## 2. How we use data and legal bases

We use data only to:

- authenticate you and manage team membership, roles, invitations, and account deletion;
- sync and display your team's shared workspace across devices;
- enforce role permissions, including coordinator-only finance records;
- show your name and authorship to teammates and maintain team history;
- provide public competition and scouting features;
- scan inventory QR labels for you on device;
- run on-device Local Assistant and Local Film Review features you request;
- maintain security, prevent abuse, enforce content rules, and troubleshoot sync or integrity failures;
- comply with legal obligations where required.

We do **not** sell your data, use it for advertising, share it for cross-context behavioral advertising, or use it for automated profiling or cross-app tracking. We do **not** use cloud AI services to process your content.

For users in the European Economic Area (EEA), the United Kingdom, or Switzerland, our legal bases under the GDPR and UK GDPR are:

- **Contract (Article 6(1)(b)):** processing needed to create your account, provide the team workspace, sync records, and respond to deletion requests.
- **Legitimate interests (Article 6(1)(f)):** keeping the service secure, preventing abuse and fraud, enforcing content rules, maintaining team history, and fixing sync failures. These interests are balanced against your rights.
- **Legal obligation (Article 6(1)(c)):** processing required to comply with applicable law or valid legal requests.
- **Consent (Article 6(1)(a)):** optional features that ask for your consent, such as the in-app AI Data Disclosure. You can withdraw consent at any time; withdrawal does not affect earlier processing.

## 3. How data is shared

- **Your team:** active members of your workspace can see team content allowed by their role. Team administrators, coaches, and mentors can see finance records; members, scouts, and viewers cannot. Team administrators can see roster and invitation records.
- **Service providers:** Google Firebase (Authentication, Cloud Firestore) and Google Sign-In provide authentication, database storage, and sync for the `wild-circuits-team-hub` Firebase project. Apple provides Sign in with Apple, Apple Intelligence on-device processing, and app distribution. FTCScout provides public FTC data. Hugging Face hosts optional local model files. These providers process data to provide their services, under their own privacy policies and terms. We do not authorize any provider to sell your data or use it for cross-context behavioral advertising.
- **Legal and safety:** We may disclose data if required by law, or if necessary to protect the safety, rights, or property of team members, the public, or the operator.
- **Account deletion handoff:** If you are the sole active administrator of a team with other active members, you must choose a successor administrator before deletion so the team is not left unmanaged. That change is recorded in the team's membership records.

We do not sell personal information, do not rent it, and do not share it for cross-context behavioral advertising as defined by the California Consumer Privacy Act (as amended by the CPRA) or similar laws.

## 4. Security

We use Firebase Authentication, Firestore security rules, HTTPS/TLS for all network requests, role-based access controls, iOS data protection for local snapshots and queues, and the iOS Keychain for authentication tokens. The app's `Info.plist` sets no insecure transport exceptions. Camera frames for QR scanning are processed on device and are not stored or uploaded. No secret server API keys are embedded in the app; the Firebase iOS configuration file contains only public client identifiers. No method of transmission or storage is completely secure; report a security concern by email to ftc36611@gmail.com.

## 5. Retention and deletion

You can delete your account in the app from **Settings → Delete Account**. Deletion requires recent reauthentication and, when you are the only active administrator of a team with other active members, a handoff to another active teammate. The app then deletes your Firebase Authentication account, membership index, personal watchlists for current memberships, your own invitation in teams you administer, local workspaces for current memberships, local AI answer reports, and the local cleanup retry journal. Pending invitations are canceled for a team left with no administrator. Firebase Authentication records and Firestore data are retained while your account is active.

**What remains after account deletion:** Team-owned records, chat, announcements, reports, and history remain with the team so other members do not lose their work. Your inactive member document retains your display name, a role normalized to `member`, and no email address. Authorship references in team records remain as your Firebase UID. Pending invitations for a team that keeps an administrator remain and contain the invited email address. Local cleanup is retried from a durable journal if a removal fails. We do not automatically anonymize retained team history.

To request access, correction, export, or erasure of personal data that remains in a team workspace, email us at ftc36611@gmail.com. A team administrator can also transfer or remove team content. We will respond within the time required by applicable law and may need to verify your identity. Backup copies may persist for a limited period under our service providers' backup retention before being overwritten. Public FTC data cached on your device is removed when you delete the app or the account's local workspace.

## 6. Your privacy rights

### EEA, UK, and Swiss users (GDPR / UK GDPR)

You have the right to:

- access the personal data we hold about you and receive a copy;
- correct inaccurate or incomplete personal data;
- erase personal data (subject to team history that belongs to your team and legal obligations);
- restrict processing or object to processing based on legitimate interests;
- data portability for data you provided, where processing is based on contract or consent;
- withdraw consent at any time where processing is based on consent;
- lodge a complaint with your local data protection authority.

### California and other US state residents (CCPA / CPRA and similar laws)

You have the right to:

- know what categories and specific pieces of personal information we collect, use, disclose, or sell or share, and the purposes and categories of recipients;
- request deletion of personal information, subject to exceptions such as completing a team transaction, security, or legal obligations;
- correct inaccurate personal information;
- opt out of the sale or sharing of personal information and of targeted advertising. **We do not sell or share personal information, and we do not use or disclose sensitive personal information for inferring characteristics or for purposes other than providing the service.** Because we do not sell or share personal information, no opt-out request is needed, and we honor Global Privacy Control signals as a no-sale/no-sharing signal;
- limit the use and disclosure of sensitive personal information (we do not collect sensitive personal information for inferring characteristics);
- not be discriminated against for exercising your rights;
- use an authorized agent, with proof of authorization.

We do not knowingly collect or sell the personal information of consumers under 16. We do not offer financial incentives for personal information.

### How to exercise your rights

Email **ftc36611@gmail.com** with the subject "Privacy request". Do not include passwords, account numbers, or student information in a public post. We may need to verify your identity and account association before acting. You can also ask your team administrator to correct or remove team content. You can delete your account directly in the app at any time.

## 7. Children's privacy

Team Hub is intended for FIRST Tech Challenge team members, mentors, and volunteers. It is not directed to children under 13, and we do not knowingly collect personal information from children under 13 without verifiable parental consent. In the EEA and UK, our services are not directed to children below the age at which they can consent to information society services without parental authorization (generally 16, or lower where member-state law provides). If a team member under 13 (or under the applicable age of digital consent) uses the app, a parent, guardian, or team mentor must authorize and supervise that use. Do not submit personal information if you are under 13 without that consent. If you believe a child under 13 provided personal information without consent, email us at ftc36611@gmail.com and we will delete it.

## 8. International users and data transfers

We are based in the United States. Our service providers (Google Firebase, Apple, FTCScout, and Hugging Face) may process data in the United States and other countries. Where required, we rely on appropriate safeguards offered by those providers, such as EU Standard Contractual Clauses, the UK International Data Transfer Addendum, or applicable adequacy decisions. You can email ftc36611@gmail.com for information about the safeguards used.

## 9. Changes to this policy

We may update this policy when the app or legal requirements change. The effective date at the top will change, and material updates will be noted in this policy and in the app Support page. Continued use after an update means you accept the updated policy to the extent permitted by law.

## 10. Contact

Questions or requests: email **ftc36611@gmail.com** with the subject "Privacy request". You can also open **Settings → Support / Contact Us** in the app, which opens Mail to the same address.
