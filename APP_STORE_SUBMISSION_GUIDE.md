# Team Hub — App Store Submission Guide

**App:** FTC Workspace (`com.wildcircuits36611.teamhub`), version 2.0 (16)
**Guide date:** December 24, 2026
**App status:** 100% free. No subscriptions, in-app purchases, ads, or tracking. We do not sell personal information.

This guide is the single checklist for the App Store Connect submission. It covers the bundled in-app legal documents and mailto contact, the App Privacy nutrition-label answers for the app code and bundled SDKs, and copy-pasteable App Review notes with demo-account guidance. It does not replace the signed build, App Store Connect record, or live device testing described in [`docs/app-store/submission-runbook.md`](docs/app-store/submission-runbook.md). For build 2.0 (16), the only build path is the Mac archive and upload in [`docs/app-store/publish-2.0-mac.md`](docs/app-store/publish-2.0-mac.md); GitHub Actions is not used.

---

## 1. In-app legal documents and contact checklist

The app does not open GitHub, Safari, or any web page for legal or support content. The legal documents are bundled in the app and read locally:

| Constant | File and declaration | Value / behavior | Used by |
|---|---|---|---|
| `LegalDocument.privacy` | `Shared/AppLinks.swift` → `PRIVACY_RESOURCE = "legal-privacy-policy"` | `Resources/legal-privacy-policy.md`, bundled and rendered in-app | First-launch consent gate, Legal consent footer, Create Account agreement, Settings → Privacy Policy, About |
| `LegalDocument.terms` | `Shared/AppLinks.swift` → `TERMS_RESOURCE = "legal-terms-of-use"` | `Resources/legal-terms-of-use.md`, bundled and rendered in-app | First-launch consent gate, Legal consent footer, Create Account agreement, Settings → Terms of Use, About |
| `LegalDocument.support` | `Shared/AppLinks.swift` → `SUPPORT_RESOURCE = "legal-support"` | `Resources/legal-support.md`, bundled and rendered in-app | In-app support reader |
| `CONTACT_EMAIL` | `Shared/AppLinks.swift` → `AppLinks.CONTACT_EMAIL` | `ftc36611@gmail.com`; contact rows open Mail with `mailto:` | Settings → Support / Contact Us, Report an App Issue, About, AI report sheet, bundled docs |

**Where the documents and contact appear**

- **First launch** (`App/ContentView.swift` → `LegalConsentGateView`): before the app opens, a full-screen gate asks the user to agree to the Privacy Policy and Terms of Use. "Agree & Continue" stores `legalConsentVersion` in AppStorage; "Decline & Exit" leaves the app. The gate is skipped for `--ui-testing-*` launches. Both documents are readable from the gate without leaving the app.
- **Sign-in screen** (`Core/Auth/AuthenticationView.swift` → `AuthenticationView`): directly below the Email, Sign in with Apple, and Google buttons, `LegalConsentFooter` shows "By continuing, you agree to our Terms of Use and Privacy Policy." Both links open the bundled documents in an in-app sheet with a Done button and at least a 44 pt tap target.
- **Create Account** (`EmailAccountView`): the create step asks for "Your name" and shows `LegalAgreementToggle`. The Create Account button stays disabled until the name is entered and the Terms of Use and Privacy Policy are agreed to. The email verification and Team Access screens keep the same consent footer.
- **Settings → Legal & Support** (`Features/Team/TeamTabView.swift` → `AccountSettingsView`): Privacy Policy and Terms of Use open the bundled documents in-app via `LegalDocumentRow`. Support / Contact Us and Report an App Issue open Mail to `ftc36611@gmail.com` via `ContactSupportRow`. Version/build are shown below.
- **Settings → About Team Hub** (`Features/Team/AboutView.swift` → `AboutTeamHubView`): shows the full creator credit "Made and created by Aabheer Singh", "FTC Team 36611 · Wild Circuits", "© 2026 Aabheer Singh. All rights reserved.", app details, in-app legal rows, and the mailto contact row. `Resources/Info.plist` sets `NSHumanReadableCopyright` to "© 2026 Aabheer Singh. All rights reserved."
- **Opening behavior** (`Shared/LegalViews.swift`): `LegalDocumentSheet` renders the bundled Markdown locally with a small SwiftUI reader. No `SFSafariViewController`, `WKWebView`, or external legal URL exists in app source.
- **AI report sheet** (`Features/Film/AIDisclosureViews.swift`): "Email Support" opens Mail to `AppLinks.supportMailURL` (`ftc36611@gmail.com`).

**App Store Connect URLs (separate from the app)**

App Store Connect still requires a public HTTPS **Privacy Policy URL** and **Support URL**. The app never opens these URLs. Use the two public GitHub links (both returned HTTP 200 on 2026-12-24): the Privacy Policy URL goes on the **App Privacy** page; the Support URL goes on the **version** page. If App Information also shows a Privacy Policy URL field, paste the same link there. No app source edit or rebuild is needed to change those listing URLs. If the documents change, update both `Resources/legal-*.md` and the copies in `docs/app-store/`, then regenerate `release/app-source-manifest.2.0.txt` with `python scripts/static-audit.py --write-manifest` because the bundled Markdown files are in the app-target manifest.

---

## 2. Bundled in-app Privacy Policy and Terms of Use

The app ships the legal text inside the bundle as `Resources/legal-privacy-policy.md`, `Resources/legal-terms-of-use.md`, and `Resources/legal-support.md`. `Shared/LegalViews.swift` renders the Markdown locally in an in-app reader; no web view, browser, or GitHub link is used. Contact rows open Mail to `ftc36611@gmail.com`.

The text below matches `docs/app-store/privacy-policy.md` and `docs/app-store/terms-of-use.md`. App Store Connect still requires a public HTTPS URL for the Privacy Policy and Support pages: paste the two public GitHub links in App Store Connect (Privacy Policy URL on the App Privacy page; Support URL on the version page). The app never opens them.

# Privacy Policy — Team Hub

**Effective date:** December 24, 2026
**App:** Team Hub (FTC team workspace), version 2.0
**Operator and data controller:** Wild Circuits FTC Team 36611, a community robotics team project
**Creator:** Aabheer Singh (FTC Team 36611 Wild Circuits)
**Contact:** ftc36611@gmail.com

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

---

# Terms of Use — Team Hub

**Effective date:** December 24, 2026
**App:** Team Hub (FTC team workspace), version 2.0
**Operator:** Wild Circuits FTC Team 36611, a community robotics team project
**Creator:** Aabheer Singh (FTC Team 36611 Wild Circuits)
**Contact:** ftc36611@gmail.com

These Terms of Use ("Terms") govern your use of the Team Hub iOS app and the team workspace service it uses (together, the "Service"). By tapping "Agree & Continue" at first launch, ticking the agreement box when you create an account, or continuing to use the Service, you agree to these Terms and to our Privacy Policy. If you do not agree, do not use the Service. The app shows the Privacy Policy and these Terms inside the app from **Settings → Legal & Support**.

Team Hub is an independent project for FIRST Tech Challenge (FTC) teams, made and created by Aabheer Singh of FTC Team 36611 Wild Circuits. It is not affiliated with, sponsored by, or endorsed by FIRST or its partners. FIRST and FTC are trademarks of their owners.

## 1. The Service is free

Team Hub is **100% free**. There are no paid features, subscriptions, in-app purchases, ads, or tracking. We do not sell your personal information. We may add or change features, but we will not charge you for the Service without clear notice and your agreement.

## 2. Eligibility and age

You must be at least 13 years old to create an account. If you are under the age of majority where you live, you must have permission from a parent, guardian, or team mentor to use the Service. The Service is not directed to children under 13, and children under 13 may not create an account or submit personal information without verifiable parental consent. If you are using the Service for a team, you confirm that your team has the authority to invite you and that the email address you use is yours or is used with permission.

## 3. Accounts and security

- Provide accurate account information, including an email address you can access and the name you want teammates to see. Team invitations are bound to the invited email address and require email verification.
- Keep your sign-in credentials and device secure. You are responsible for activity under your account. Do not share your password or sign-in codes.
- Use Sign in with Apple, Google, or email/password as available. Sign in with Apple and Google are provided by Apple and Google under their own terms.
- Tell your team administrator and email us at ftc36611@gmail.com if you believe your account is compromised.
- We may suspend or revoke access to protect the Service, users, or the security of a workspace, or if you violate these Terms.

## 4. Team workspaces and roles

A team workspace is private to its invited members. The person who creates a team becomes its first administrator. Administrators, coaches, and mentors are coordinators: they can invite members, manage roles, view coordinator-only finance records, and moderate content. Members and scouts can edit team records; viewers can read the workspace and chat but cannot edit records. Non-coordinators cannot read finance records. You are responsible for who you invite and for the role you give them.

Team records, chat, announcements, reports, and history belong to the team, not to the individual who entered them. If you leave or delete your account, team-owned records may remain with the team as described in the Privacy Policy.

## 5. Acceptable use

You agree not to:

- post or share sexual content, nudity, child sexual abuse material, hate speech, slurs, harassment, bullying, threats of violence, content that promotes self-harm or terrorism, or any other unlawful or harmful content;
- impersonate another person or misrepresent your team role;
- share another person's private information, dox, or threaten to expose or swat anyone;
- upload malware, attempt to access another team's workspace, probe or bypass Firebase security rules, scrape the Service, or reverse engineer the app except as permitted by law;
- send spam, repetitive messages, or use the Service for commercial advertising;
- use the Service to violate FIRST rules, competition rules, school policies, or applicable law;
- misuse team finance, budget, or purchasing records, or enter false approvals or payment records.

The app checks user-generated text and on-device AI inputs and outputs with a content filter. Filtering is a safeguard, not a guarantee. Team administrators, coaches, and mentors can remove reported messages and revoke access.

## 6. User-generated content and moderation

The Service allows invited team members to post chat messages, announcements, and team records. There is no public feed. Every chat message from another teammate has a visible **Report** button and **Block** button, and the same actions are available in the message context menu. Blocked teammates' messages are hidden on your device, and you can unblock them from **Team Chat → Blocked Teammates**. Team administrators, coaches, and mentors can review open reports, record a review note, and remove a reported message for the whole team. Report urgent threats or emergencies to local emergency services first.

When you post content, you represent that you have the rights to it and that it complies with these Terms. You give the operator and your team permission to host, store, sync, copy, display, and process your team content only as needed to operate the Service. This permission ends when the content is deleted, except for team history retained under the Privacy Policy and backup copies for a limited period.

## 7. AI features

- **On-device processing.** Local Assistant and Local Film Review run on your device using Apple Foundation Models on supported devices, or an optional local MLX model on supported physical iPhones. Questions, selected team facts, and film frames are not sent to a cloud AI service.
- **First-time disclosure.** Before the first AI answer, film review, or optional model download, the app shows an AI Data Disclosure naming the processing providers and what leaves the device. You must tap "I Agree" to continue. You can decline; the rest of the app still works.
- **Model download.** If you choose the optional local MLX model, the app downloads open model files over HTTPS from Hugging Face (`huggingface.co`). Only standard network information is sent for the download, not your prompts or team data. Hugging Face's terms and privacy policy apply to the download.
- **Accuracy.** AI answers can be wrong, incomplete, or out of date. They are not professional, medical, legal, safety, or competition advice. Always confirm rules, scores, and robot safety steps with official FIRST sources and your team mentors.
- **Reporting.** Every AI answer and film observation has a visible **Report** button. Reports are stored only on your device and removed when the account is deleted. Do not rely on an answer you believe is unsafe.

## 8. Third-party services

The Service uses Google Firebase (Authentication and Cloud Firestore), Google Sign-In, Sign in with Apple, and FTCScout. FTCScout provides public FTC event, team, match, and ranking data; we do not control it and it may be delayed or unavailable. Sign in with Apple and Google are subject to Apple's and Google's terms. Apple Intelligence is subject to Apple's terms. These third-party services are not controlled by us, and we are not responsible for their acts or omissions.

## 9. Account deletion

You can delete your account in the app from **Settings → Delete Account**. You must confirm your identity with your sign-in provider. If you are the only active administrator of a team with other active members, you must choose an active teammate to become administrator before deletion. Deletion permanently removes your Firebase Authentication account, membership index, personal watchlists, local workspaces, and local AI reports. Team-owned records, chat, and reports you created remain with the team as described in the Privacy Policy. The action cannot be undone.

## 10. Apple-specific terms

You acknowledge that these Terms are between you and the operator, not Apple. Apple Inc. is not a party to these Terms and has no obligation to provide maintenance or support for the Service. Apple is a third-party beneficiary of these Terms and may enforce them against you. To the extent permitted by law, Apple has no warranty obligation for the Service. You must comply with the Apple Media Services Terms and Conditions and the App Store Usage Rules when using the app.

## 11. Disclaimers

THE SERVICE IS PROVIDED "AS IS" AND "AS AVAILABLE" TO THE MAXIMUM EXTENT PERMITTED BY LAW. WE DISCLAIM ALL WARRANTIES, EXPRESS OR IMPLIED, INCLUDING IMPLIED WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NON-INFRINGEMENT. We do not warrant that the Service will be uninterrupted, error-free, secure, or that data will never be lost or delayed. Team records and sync depend on third-party services and your network connection. Keep your own backups of important team data. Nothing in these Terms limits rights that cannot be limited under applicable consumer law.

## 12. Limitation of liability

TO THE MAXIMUM EXTENT PERMITTED BY LAW, THE OPERATOR AND ITS VOLUNTEERS, MENTORS, AND TEAM MEMBERS WILL NOT BE LIABLE FOR ANY INDIRECT, INCIDENTAL, SPECIAL, CONSEQUENTIAL, OR PUNITIVE DAMAGES, OR FOR LOSS OF DATA, PROFITS, OR GOODWILL, ARISING FROM OR RELATED TO THE SERVICE, EVEN IF ADVISED OF THE POSSIBILITY. TO THE MAXIMUM EXTENT PERMITTED BY LAW, THE TOTAL LIABILITY OF THE OPERATOR FOR ANY CLAIM RELATING TO THE SERVICE WILL NOT EXCEED THE GREATER OF (A) THE AMOUNT YOU PAID US FOR THE SERVICE (WHICH IS ZERO) OR (B) THE MINIMUM AMOUNT REQUIRED BY APPLICABLE LAW. Some jurisdictions do not allow certain limitations, so some of these limits may not apply to you.

## 13. Indemnity

To the extent permitted by law, you agree to protect and hold harmless the operator and its volunteers, mentors, and team members from claims, losses, and reasonable costs (including reasonable legal fees) arising from your content, your violation of these Terms, or your violation of another person's rights.

## 14. Termination

You may stop using the Service at any time and delete your account in the app. We may suspend or end your access if you violate these Terms, if required by law, or if needed to protect users or the Service. Sections about team content, disclaimers, limitation of liability, indemnity, and governing law survive termination.

## 15. Governing law and disputes

These Terms are governed by the laws of the United States and the state in which the operator is located, without regard to conflict-of-laws rules. You and the operator agree to first try to resolve any dispute informally by email at ftc36611@gmail.com. Any dispute that cannot be resolved informally will be brought in a court of competent jurisdiction in the operator's state, unless applicable law gives you the right to bring a claim in your local courts. Nothing in these Terms removes mandatory consumer protections in your country of residence.

## 16. Changes to these Terms

We may update these Terms when the Service or legal requirements change. The effective date at the top will change, and material updates will be noted in these Terms and in the app Support page. If you continue to use the Service after an update, you accept the updated Terms to the extent permitted by law.

## 17. Contact

Questions about these Terms: email **ftc36611@gmail.com**. You can also open **Settings → Support / Contact Us** in the app, which opens Mail to the same address.

---

## 3. App Store Connect "App Privacy" nutrition label answers

These answers cover the app code, `Resources/PrivacyInfo.xcprivacy`, and the privacy manifests bundled with the pinned SDK versions: Firebase 12.6.0 (`FirebaseAuth`, `Firestore`/`FirestoreSwift`, `FirebaseCore`), GoogleSignIn 9.0.0, MLX 0.31.6 / MLXLM 2.31.3, and Apple Sign in with Apple. No advertising, analytics, crash-reporting, or tracking SDK is linked.

**Checked against the signed build on 2026-12-24:** every `PrivacyInfo.xcprivacy` inside the signed 2.0 (15) IPA (artifact `FTCTeamHub-app-store-5`) was parsed. The app target declares the six app-collected types; `GoogleSignIn_GoogleSignIn` declares eight types (Name, Email Address, Phone Number, Other Data Types, Coarse Location, User ID, Device ID, Other Usage Data); `FirebaseAuth` declares User ID and Other Diagnostic Data; `FirebaseFirestore` and `FirebaseFirestoreInternal` declare Other Diagnostic Data; all other bundles declare no data types. The app manifest and SDK pins are unchanged in 2.0 (16). The complete click-by-click checklist is in [`docs/app-store/app-store-connect-listing.md`](docs/app-store/app-store-connect-listing.md) section 2.

### Step-by-step in App Store Connect

1. Open **App Store Connect → My Apps → FTC Workspace → App Privacy**.
2. Click **Get Started** (or **Edit** if answers already exist).
3. **"Do you or your third-party partners collect data from this app?"** → select **"Yes, we collect data from this app"** → **Next**.
4. Select all **12 data types** from Table A and Table B below → **Save**: Contact Info (Name, Email Address, Phone Number), Financial Info (Other Financial Info), Location (Coarse Location), User Content (Emails or Text Messages, Other User Content), Identifiers (User ID, Device ID), Usage Data (Other Usage Data), Other Data (Other Data Types) and Diagnostics (Other Diagnostic Data).
5. In the **Data Types** section, click each data type and answer the questions:
   - **Purposes:** the "Purposes to select" column.
   - **Linked to the user's identity?** **Yes** for every row in Table A; **No** for the row in Table B.
   - **Used for tracking?** **No** for every row. The app has no App Tracking Transparency prompt, no IDFA/AdSupport use, `NSPrivacyTracking = false`, and empty `NSPrivacyTrackingDomains` in `Resources/PrivacyInfo.xcprivacy`.
6. Click **Save**. In the product page preview: **Data Used to Track You** has no rows, **Data Linked to You** shows the Table A rows, and **Data Not Linked to You** shows the Table B row.
7. Click **Publish** and confirm. Before publishing, you can optionally generate the Xcode Privacy Report on a local 2.0 (16) archive (**Product → Archive → Generate Privacy Report**) and confirm it lists the same data types.

### Table A — Data Linked to You

| App Store Connect category | Data type | Purposes to select | Used for tracking? | Why it is collected / SDK source |
|---|---|---|---|---|
| Contact Info | **Name** | App Functionality | No | Display name from Sign in with Apple, Google Sign-In, or the team roster. Declared by app manifest, GoogleSignIn manifest, and FirebaseAuth usage (display name). |
| Contact Info | **Email Address** | App Functionality | No | Sign-in identity, email verification, team invitations. Declared by app manifest and GoogleSignIn manifest. |
| Contact Info | **Phone Number** | App Functionality | No | **SDK-declared only.** The app has no phone sign-in, no phone field, and no phone verification code. GoogleSignIn 9.0.0's bundled `PrivacyInfo.xcprivacy` declares Phone Number; keep this row for manifest parity unless the Xcode Privacy Report for the signed build does not list GoogleSignIn Phone Number. |
| Financial Info | **Other Financial Info** | App Functionality | No | Team budget categories, ledger entries, purchase requests, approvals, and payments stored in coordinator-only Firestore records. |
| Location | **Coarse Location** | App Functionality | No | **SDK-declared only.** GoogleSignIn 9.0.0's bundled manifest declares Coarse Location. App code has no location permission or Location Services API use. Remove this row only if the signed build's Xcode Privacy Report no longer lists it. |
| User Content | **Emails or Text Messages** | App Functionality | No | Team chat messages, announcements, and message reports. |
| User Content | **Other User Content** | App Functionality | No | Tasks, notes, scouting reports, robot and readiness records, issues, practice and meeting records, part plans, CAD references, battery logs, film markers/notes, and message report text. Film files and prompts/frames used by Local Assistant stay on device and are not collected. |
| Identifiers | **User ID** | App Functionality, Analytics | No | Firebase Authentication UID, membership index, authorship references. GoogleSignIn's manifest declares User ID for App Functionality and Analytics; FirebaseAuth's manifest declares User ID for App Functionality. Select both purposes for manifest parity. |
| Identifiers | **Device ID** | Analytics | No | **SDK-declared only.** GoogleSignIn 9.0.0's bundled manifest declares Device ID for Analytics. The app does not use IDFA, IDFV for tracking, or any advertising identifier. |
| Usage Data | **Other Usage Data** | Analytics | No | **SDK-declared only.** GoogleSignIn 9.0.0's bundled manifest declares Other Usage Data for Analytics. |
| Other Data | **Other Data Types** | App Functionality, Analytics | No | **SDK-declared only.** GoogleSignIn 9.0.0's bundled manifest declares Other Data Types for App Functionality and Analytics. |

### Table B — Data Not Linked to You

| App Store Connect category | Data type | Purposes to select | Used for tracking? | Why it is collected / SDK source |
|---|---|---|---|---|
| Diagnostics | **Other Diagnostic Data** | Analytics | No | FirebaseAuth and Firestore Swift manifests declare Other Diagnostic Data (not linked, Analytics) for SDK diagnostics and service performance. The app does not link an analytics or crash-reporting SDK and does not use this data for tracking. If the Xcode Privacy Report also lists `FirebaseInstallations`, its manifest declares the same Other Diagnostic Data row. |

### Data types to leave OFF

Do **not** add any of these unless you later add a feature and update `PrivacyInfo.xcprivacy`, the policy, and this guide: Health & Fitness; Physical Address; Other Contact Info; Payment Info; Credit Info; Precise Location; Sensitive Info; Photos or Videos (camera QR frames are processed on device and never stored or uploaded; imported film stays on device); Audio Data; Contacts; Browsing History; Search History; Purchases; Product Interaction; Advertising Data; Crash Data; Performance Data; Fitness; Environment Scanning; Hand & Body; Head; Emails or Text Messages *sent by the app's mail composer* (the app does not use a mail composer).

### Notes that keep the label accurate

- **No tracking / no ATT:** No `AdSupport`, `AppTrackingTransparency`, IDFA, analytics SDK, or ad SDK is linked. Do not enable "Used for Tracking" on any row. The Analytics purpose on SDK-declared rows comes from vendor privacy manifests (GoogleSignIn, FirebaseAuth, Firestore), not from app analytics code; the Privacy Policy explains this.
- **Account requirement (Guideline 5.1.1(ii)):** Team Hub's core features are shared team workspaces. Every workspace record is private to invited members and protected by Firestore role rules, and public FTC event/team/scouting data is supporting context inside a workspace rather than a standalone anonymous app. The app therefore requires a verified account before Team Access; no account-free section is advertised. Keep this explanation in App Review Notes.
- **100% free:** Price is Free in App Store Connect; there are no in-app purchases, subscriptions, ads, or external purchase links.
- **SDK manifests are conservative:** GoogleSignIn's manifest lists categories that the app code never requests (Phone Number, Coarse Location, Device ID, Other Usage Data, Other Data Types). Apple expects the App Privacy label and the Privacy Report to agree, so the rows marked SDK-declared are included for parity. Verify the generated Privacy Report on the signed archive; if the pinned GoogleSignIn version in that archive lists fewer types, remove the corresponding SDK-only rows. Never remove an app-collected row: Name, Email Address, Other Financial Info, Emails or Text Messages, Other User Content, User ID.
- **Firebase API key:** `Resources/GoogleService-Info.plist` contains the public Firebase iOS client configuration, not a server secret. Server-side secrets must never be added to the app; there are none in this repository. If you later add a backend proxy or AI provider, put keys in `.env` on the server (`.env` and `*.p8` are already in `.gitignore`) and update this label and the policy.
- **Privacy manifest:** `Resources/PrivacyInfo.xcprivacy` declares tracking disabled, the six app-collected data types above, and Required Reason APIs `UserDefaults` (`CA92.1`) and Disk Space (`E174.1`). `UserDefaults` stores only app preferences, drafts, cached public data, invite codes, and local AI answer reports; auth tokens are kept in the iOS Keychain by the Firebase Authentication SDK. Disk space is checked only before the optional local model download. No file-timestamp, system-boot-time, or active-keyboard APIs are used in app code.

---

## 4. App Store Connect review notes and demo credentials

### Copy-paste review notes (App Review Information → Notes)

Paste this block into **Notes** (limit **4,000 bytes**). With placeholders it is about 3,200 bytes. Replace `<admin-email>`, `<admin-password>`, `<viewer-email>`, `<viewer-password>` and `<workspace-code>` with the real values. App Store Connect has only one username/password pair, so put the administrator pair in **Sign-In Information** and keep the viewer account and workspace code in this Notes text. Apple's help says: "Details for additional accounts should be included in the Notes field."

```text
Team Hub (App Store name: FTC Workspace) is a free team workspace app for FIRST Tech Challenge teams. No ads, in-app purchases, subscriptions or tracking. It is an independent project, not affiliated with or endorsed by FIRST. FTCScout provides public FTC event and match data.

DEMO ACCOUNTS (email/password; keep both active during review)
- Administrator / coordinator (also in Sign-In Information): <admin-email> / <admin-password>
- Viewer / restricted finance: <viewer-email> / <viewer-password>
- Workspace code: <workspace-code>

WHAT TO TEST
1. First launch and legal: Agree & Continue gate before sign-in. Privacy Policy and Terms of Use open inside the app; no browser is used. Hub > Settings > Legal & Support has the same documents and Support opens Mail to ftc36611@gmail.com. Settings > About Team Hub shows the creator credit.
2. Sign in: use the administrator account with email/password. Sign in with Apple and Google are also on the sign-in screen.
3. Workspace: Team Access lists "Wild Circuits Reviewer Demo". Open it. It is seeded with sample tasks, a notebook entry, inventory, a robot issue, a meeting, chat and finance records. No real student data is used.
4. Roles and finance: the administrator is a coordinator and sees Finance & Budget, Procurement and Message Reports in Hub. Sign out and sign in with the viewer account. If the workspace is not listed yet, open Join a Team, enter the workspace code, and tap Accept Invitation. The viewer has no Finance & Budget row; Operations Overview shows the restricted-finance notice and finance records cannot be read.
5. Invites: Hub > Invite a Teammate creates an email-bound invitation. Roles are listed on single lines: Member, Scout, Viewer, Mentor, Coach. The app shows the invite link and code; it does not send email.
6. Chat safety: Team Chat messages from another teammate have Report and Block. Coordinators can open Message Reports and remove a reported message. Team Chat > Blocked Teammates unblocks someone.
7. Account deletion: Hub > Settings > Delete Account. Use a fresh disposable account, not the demo accounts (for example, sign in with Sign in with Apple first to create one). A fresh account with no team shows reauthentication, Type DELETE to confirm, and Delete Account Permanently. An account that is the only administrator of a team with another active member also shows the Ownership handoff picker before deletion.
8. Local Assistant (optional): a first-time AI Data Disclosure requires I Agree. Processing is on device (Apple Foundation Models, or an optional ~290 MB local model on supported physical iPhones; at least 5 GB RAM and 700 MB free). The app works fully without AI. Camera access is only for inventory QR scanning; frames stay on device.
9. Offline: cached non-finance data reopens offline. Coordinator finance needs an online role check.

NOTES FOR REVIEW
- Account required: the core features are private team workspaces; there is no anonymous or public section. Public FTC data is context inside a workspace only.
- No App Tracking Transparency prompt. No data is used for tracking.
- Sign in with Apple and Google need real provider accounts and a network connection.
```

### Demo credentials setup (paste only in App Store Connect)

Never commit real credentials, passwords, verification links, `.p8` keys, or service-account JSON to this repository. The full walkthrough with exact app labels and sample records is section 7 of [`docs/app-store/app-store-connect-listing.md`](docs/app-store/app-store-connect-listing.md). In short:

1. **Pick two mailboxes you control.** Gmail `+` aliases of your own account work (for example `yourname+reviewadmin@gmail.com` and `yourname+reviewviewer@gmail.com`). Use a different strong password for each and keep both in a password manager. Do not use a personal Apple ID, a student's email, or a shared password.
2. **Create the administrator account in the signed TestFlight build 2.0 (16):** Continue with Email → Create an Account → name `Review Admin` → open the verification email link → **I’ve Verified My Email**.
3. **Create and seed the workspace as the administrator:** Team Access → Create a Team → `Wild Circuits Reviewer Demo`, FTC team number `36611`, unique lowercase workspace code (for example `review-wildcircuits-2026`) → Create Team. Add sample records through the app: a task (Hub → Work), notebook entry (Work → Notebook), inventory part and robot issue (Hub → Pit), meeting (Hub → Meetings & Minutes), budget category and expense (Hub → Finance & Budget), and a Team Chat message. A scouting report is optional (it needs public FTCScout data and an event schedule). Copy the workspace code from the Hub masthead.
4. **Invite the second reviewer account:** Hub → Invite a Teammate → viewer email → Role **Viewer** → Create Invitation. The app does not send email; the email must match the viewer sign-in exactly.
5. **Create the viewer account and join:** sign out, Create an Account with name `Review Viewer` and the viewer email, verify it, then Team Access → Join a Team → workspace code → Accept Invitation. Confirm the viewer has no Finance & Budget row and Operations Overview shows the restricted-finance notice.
6. **Test both accounts on the signed build**, then enter values only in App Store Connect → App Review Information:
   - Sign-in required: **Yes**
   - User name: demo administrator email
   - Password: its password
   - Notes: the block above with the real `<admin-email>`, `<admin-password>`, `<viewer-email>`, `<viewer-password>` and `<workspace-code>` values (limit 4,000 bytes). App Store Connect has only one username/password pair; the viewer account and workspace code belong in Notes.
   - Contact Information: your name, a monitored email, and a phone number in international format
7. **Keep both accounts and the workspace active until review completes.** Do not change the passwords or delete the accounts after submitting. Do not put demo credentials in screenshots, public issues or `docs/app-store/review-notes.md`.

`docs/app-store/review-notes.md` is the detailed companion to the notes block; paste the block above (not the whole file). Keep real values out of that file.

---

## Final submission checklist

- [ ] Use the two public links that returned HTTP 200 on 2026-12-24 (exact URLs in [`docs/app-store/publish-2.0-mac.md`](docs/app-store/publish-2.0-mac.md) Step 10): Privacy Policy URL on the **App Privacy** page and Support URL on the **version** page. The app does not open these URLs.
- [ ] Save the Firebase Apple provider fields in `wild-circuits-team-hub` (runbook step 4) and confirm Sign in with Apple works on build 2.0 (16) before submitting.
- [ ] Run `python scripts/static-audit.py --write-manifest` after any app-target source change, then `python scripts/swift-sanity.py` and `python scripts/static-audit.py`; both must pass.
- [ ] Confirm CI passes on the commit you submit (unit, UI, emulator, static audit, unsigned IPAs).
- [x] Build and upload the signed 2.0 (13) archive with the four Apple secrets: run `51501641803` (run 3, commit `7323020`) uploaded it to App Store Connect on 2026-12-24; the downloaded IPA passes `verify-ipa.py --signed`.
- [x] Uploaded builds **2.0 (14)** (run `51517258062`, commit `32f2b9d`) and **2.0 (15)** (run `51524324170`, commit `27fce07`); the build 15 IPA passes `verify-ipa.py --signed --version 2.0 --build 15`.
- [x] Firestore security-pass rules deployed to `wild-circuits-team-hub` on 2026-12-24 15:02 UTC (ruleset `3e605f0f-a46e-4292-bbe6-b9152bbe0fda`, identical to `firebase/firestore.rules`).
- [ ] Archive and upload build **2.0 (16)** from `main` in Xcode on the Mac only; follow [`docs/app-store/publish-2.0-mac.md`](docs/app-store/publish-2.0-mac.md). GitHub Actions is not used: do not start run 6, and never upload build 16 twice.
- [x] Compare the bundled privacy manifests with Section 3: every `PrivacyInfo.xcprivacy` in the signed 2.0 (15) IPA was parsed on 2026-12-24 and the 12-type answers match. An Xcode Privacy Report on a local 2.0 (16) archive is an optional extra check.
- [x] Re-run the **App Store screenshots** workflow after the login footer, Settings legal rows, and Team Access footer changes: run `51435711687` on commit `c3f9b09`, 10 PNGs per set, 30 PNGs reviewed.
- [ ] Upload the refreshed ten-screen sets from `docs/app-store/screenshots/` (6.3-inch iPhone medium required, 13-inch iPad required, 6.9-inch iPhone optional).
- [ ] Complete the App Store Connect listing with the exact answers and the two demo accounts in [`docs/app-store/app-store-connect-listing.md`](docs/app-store/app-store-connect-listing.md): App Privacy (Section 3), age rating 13+ (calculated 9+, override to 13+), pricing Free, availability All Countries or Regions, export compliance (exempt encryption only), and the Section 4 review notes (under 4,000 bytes; viewer account and workspace code in Notes).
- [ ] Complete a clean-device TestFlight walkthrough before submitting for review.
