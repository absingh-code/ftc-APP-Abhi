# App Store Readiness Audit — Team Hub 2.0

**Audit date:** 2026-12-20
**Source version:** 2.0 (11), bundle ID `com.wildcircuits36611.teamhub`
**Audited by:** source, rules, docs and asset review on Windows, plus GitHub Actions macOS build/test results and live backend REST smoke tests. No paid Apple Developer account or App Store Connect access was available.

## Verdict

**Not ready to submit yet.** Since the 2026-12-16 audit, the 2.0 app now compiles and passes tests on macOS CI, the shared Firebase backend `wild-circuits-team-hub` is live and smoke-tested, and both unsigned 2.0 (11) IPAs are built and verified. Submission still needs a paid Apple Developer membership (for example through the Hack Club Cider grant), Sign in with Apple capability and Firebase Apple provider, a signed archive, live device/account tests, App Store screenshots for submission, and the App Store Connect record. Do not submit the 1.5 IPAs as 2.0: they do not contain the 2.0 features, account lifecycle work, embedded live config or App Store metadata.

CI run `50586177643` on commit `bac18cc` passes all four jobs (`firebase`, `ipa`, `film-ipa`, `simulator`). The simulator job runs **20 unit tests, 2 native integration tests and 10 UI smoke tests**, the Firestore/Auth emulator passes **176/176 tests**, and the static audit and Swift structural checks pass. These results prove the app builds and the tested flows work in the simulator; they do not replace a signed build, interactive live Google/Apple sign-in, or physical-device testing.

## Source fixes completed in this pass

| Gap found | Fix in this repository | Verification |
|---|---|---|
| App target had no privacy manifest | Added `Resources/PrivacyInfo.xcprivacy` with tracking disabled, seven collected-data declarations linked to the user for App Functionality, and required-reason APIs `UserDefaults` (`CA92.1`) and Disk Space (`E174.1`) | `static-audit.py` parses and checks the manifest; plist parses with Python `plistlib` |
| No export-compliance declaration | Added `ITSAppUsesNonExemptEncryption = false` to `Resources/Info.plist` for the app's standard exempt encryption (HTTPS/TLS through Apple and Firebase SDKs) | `static-audit.py` checks the key; still confirm the answer in App Store Connect |
| App Store privacy/support text absent | Added `docs/app-store/privacy-policy.md`, `support.md`, `app-store-listing.md`, `review-notes.md`, and this audit | Files are linked from Settings and checked by the static audit |
| No in-app privacy/support entry point | Settings now links to Privacy Policy, Support, and the new issue tracker | Source review; needs Xcode build/UI check on Mac |
| App icon compliance not checked | Confirmed the 1024×1024 icon is opaque RGB PNG with no alpha channel; audit now checks it | PNG header check and `static-audit.py` |
| Audit assumed `HEAD` stays on the 1.5 release commit | Audit now requires the 1.5 artifact commit in `release/commit.txt`, and accepts a newer `HEAD` only when the 1.5 release commit is an ancestor | Audit self-test and run on the new history |
| Removed or moderated chat messages stayed in the reporter chat | `SharedWorkspace.openChat()` checks the server before retaining a message that leaves the live page, and `closeChat()` resets pagination state | Native moderation test passes in CI; 176/176 emulator rules tests pass |
| Fresh Mac builds showed “Sign-in unavailable” and needed a hand-downloaded Firebase file | Tracked the live public Firebase client config at `Resources/GoogleService-Info.plist` and the matching Google callback in `Resources/Info.plist` | Static audit checks bundle ID, project ID and callback; fresh build needs no Firebase setup |
| iOS 26 floating tab bar could cover bottom content | Added bottom safe-area clearance to Home, Hub and Robot Issue, plus a keyboard Done button on Robot Issue | UI test verifies the keyboard dismisses and History is visible above the tab bar in CI screenshot `robot-issue-dark.png`; Home and Hub use the same inset and need a device check |
| Team create/join edge cases could downgrade or misroute a member | `acceptInvite` validates the invite role, keeps an active member's current role, refuses to switch to a different existing team, maps offline/expired/used errors, reloads memberships without auto-selecting an old team, then opens the newly joined team. `createTeam` checks the 80-character rule limit on Unicode scalars and clarifies connectivity errors. Invite text now says sign-in email instead of Google email | CI run `50586177643` compiles the view-model and passes 20 unit tests. The 176/176 emulator tests mirror the same workspace, invite and membership writes for real email/password create-team, invite, join, unverified denial, no role downgrade, revoke, re-invite and rejoin. No automated test calls `acceptInvite` or `createTeam` directly; those client branches are compiled and reviewed only |
| Settings and docs links used the old repository name | Updated Settings links, App Store docs, README, index page, portfolio and archive links to `absingh-code/ftc-APP-Abhi` | Privacy Policy, Support and issue URLs returned HTTP 200 in a signed-out check on 2026-12-20; static audit checks the live URL |

## App Review Guidelines cross-check

| Guideline area | Status | Evidence and remaining action |
|---|---|---|
| **1.2 User-generated content** | Source + simulator build; **device review open** | Private team workspaces, role-gated membership, message reporting (`Report Message`), Block/Unblock controls, team-lead report review with `Remove Message` (deletes the message for the workspace, requires a review note, closes open reports for it, coordinator-only in Firestore rules), revocation, and admin promotion exist. The app is invitation-only and has no public feed. Add the Support link (present) and explain team moderation in App Review Notes. Verify report/block/removal flows on a signed device build. |
| **2.1 App completeness / crashes** | Build and simulator tests pass; **device review open** | CI run `50586177643` (commit `bac18cc`) passes all four jobs; simulator tests cover 20 unit, 2 native integration and 10 UI smoke tests, and 176/176 emulator tests pass. Live REST smoke test covered email/password workspace creation and chat. Still run the full live-account and device matrix on a signed build before submission. |
| **2.3 Accurate metadata** | Draft ready; **not submitted** | Draft name, subtitle, description, keywords, category, and disclaimers are in `app-store-listing.md`. Do not claim FIRST affiliation. The 17 CI captures in `docs/screenshots/` are internal 2.0 simulator screenshots on iPhone 17 Pro only; capture accepted iPhone and iPad sets for App Store Connect. |
| **2.5.1 Public APIs / software requirements** | Pass at source level | Standard SwiftUI, SwiftData, Firebase, GoogleSignIn, Sign in with Apple, AVFoundation, Vision/MLX packages only. No private APIs found. |
| **3.1.1 In-app purchase** | Not applicable | App is free; no digital goods are sold and no external purchase links exist. Team budget/ledger entries are bookkeeping records, not payments or donations. |
| **4.2 Minimum functionality** | Pass at source level | Real match-day, scouting, chat, engineering, Operations, film and local assistant features; backend required. Verify on device. |
| **4.8 Login services** | Source compiled; **Apple capability/provider not enabled** | Google Sign-In and Email/Password are enabled on live `wild-circuits-team-hub`; interactive Google sign-in and email delivery are still untested. Sign in with Apple is included using `SignInWithAppleButton`; `project.yml` and both entitlements enable `com.apple.developer.applesignin`. The unsigned CI IPAs cannot use the capability. Once Apple Developer membership is active, enable the capability on the App ID, regenerate the profile, configure the Firebase Apple provider (Services ID + OAuth code flow) and test a real Apple sign-in. |
| **5.1.1 Collection and use** | Source/docs aligned; **URLs live-verified** | Privacy policy and support docs exist at live URLs: `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/privacy-policy.md` and `https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/support.md` (both returned HTTP 200 in a signed-out check on 2026-12-20 after the repository rename). App Store Connect privacy answers must match `PrivacyInfo.xcprivacy` and the policy. |
| **5.1.1(v) Account deletion** | Source compiled; **must test live** | In-app **Settings → Delete Account** supports reauthentication, sole-admin handoff, invite cancellation, Firebase user deletion, local cleanup and retry journal. Team-owned records and inactive display names remain as disclosed in the policy. Emulator tests cover rules paths; test with Google, email/password, and Apple accounts on a signed device build. |
| **5.1.2 Data use and tracking** | Pass at source level | No ads, analytics, or tracking SDKs; no App Tracking Transparency prompt is needed; `NSPrivacyTracking = false`. Local assistant processing stays on device; only the open-model download contacts Hugging Face. Film files stay on device. Verify the Xcode privacy report against the manifest. |
| **5.1.4 Kids Category / children's privacy** | Policy ready | Do not select the Kids Category or Made for Kids. Policy states the app is for FTC teams and is not directed to children under 13 without parent/guardian/mentor supervision. Complete the age-rating questionnaire in App Store Connect. |
| **5.1.5 Location** | Not applicable | No location APIs or location permission strings. |
| **Export compliance** | Source key added | `ITSAppUsesNonExemptEncryption = false` in `Info.plist`. Confirm in App Store Connect that only exempt standard encryption is used; if you add non-exempt encryption later, update this and file the required documentation. |
| **Privacy manifest / required reason APIs** | Present in unsigned CI IPAs; **verify signed archive report** | App manifest is embedded in both unsigned 2.0 CI IPAs. Firebase and GoogleSignIn SDKs ship their own privacy manifests; after archiving the signed build on Mac, use **Generate Privacy Report** and verify all bundled SDK manifests and required-reason reasons. Required reasons declared: `UserDefaults` `CA92.1`, Disk Space `E174.1`. |
| **App icon** | Pass | 1024×1024 opaque RGB PNG in the single-size iOS app icon set. |
| **iPad support** | Source configured; **iPad untested** | `TARGETED_DEVICE_FAMILY = "1,2"` and all iPad orientations are declared. All CI simulator tests ran on iPhone 17 Pro only. App Store requires iPad screenshots and iPad review still needs layout testing. If iPad layout cannot be tested before submission, temporarily set the target to iPhone only and remove the iPad screenshot requirement. |

## Completed since the first audit (2026-12-17)

- **Live shared backend:** Firebase project `wild-circuits-team-hub` with iOS app registered for `com.wildcircuits36611.teamhub`, Email/Password and Google providers enabled, authorized domains set, Firestore Native `(default)` in `nam5`, deployed rules and `records.data` index override. The live Firestore API rejected the former `messages` composite index as unnecessary, so `firestore.indexes.json` has no composite indexes. A REST smoke test verified workspace creation, admin member + membership index, chat posting and the ordered chat query; test data and account were deleted.
- **CI build and tests:** Run `50586177643` (commit `bac18cc`) passes `firebase`, `ipa`, `film-ipa` and `simulator`: 20 unit + 2 native integration + 10 UI smoke tests and 176/176 emulator tests. Both unsigned 2.0 (11) IPAs were verified with embedded live plist, URL scheme, privacy manifest and export-compliance key; SHA-256 values match each artifact's `sha256.txt`.
- **Onboarding edge cases and repository rename (2026-12-20):** commit `bac18cc` fixes team create/join error handling, role preservation for active members, new-team selection, and the sign-in email wording. Added real Auth emulator email/password setup, invite, join, unverified denial, revoke, re-invite and rejoin tests (176/176 total). Updated Settings and all live links after the repository rename to `absingh-code/ftc-APP-Abhi`; old links redirect.
- **Quality and moderation fixes:** Renamed the SwiftData stored field `updated` to `updatedAt` with a migration hint on all nine models (it reset timestamps to Jan 1, 2001), removed the computed `updated` aliases and moved every call site to `updatedAt`, and added a static-audit guard against stored fields named `updated`. Added coordinator removal of reported chat messages with a required review note, open-report closure, a coordinator-only delete rule, emulator rule coverage and a native integration test; the live `wild-circuits-team-hub` rules were redeployed on 2026-12-17. Fixed the Accessibility XXXL sign-in layout with a UI test, stabilized UI scrolling, matched chat index config to the automatic-index query, removed the launch overlay, and changed Mute/Unmute to Block/Unblock for UGC clarity.
- **Screenshots:** The 17 captures in `docs/screenshots/` are from the 2.0 CI run `50231836590`.

## Blocking work before submitting

The repository is live at `https://github.com/absingh-code/ftc-APP-Abhi` (renamed from `ftc-engineering-portfolio`), and its Privacy Policy, Support and issue URLs returned HTTP 200 in a signed-out check on 2026-12-20. Remaining blockers:

1. **Apple Developer membership and signing:** apply to the Apple Developer Program (for example through the Hack Club Cider grant, or paid). See [`apple-developer-cider.md`](apple-developer-cider.md) for the Cider checklist, draft submission, and Apple enrollment/signing handoff. Enable Sign in with Apple on App ID `com.wildcircuits36611.teamhub`, regenerate the provisioning profile, configure the Firebase Apple provider (Services ID + OAuth code flow for revocation) and create a signed archive. Confirm `codesign -d --entitlements :-` includes `com.apple.developer.applesignin` and the embedded plist is `wild-circuits-team-hub`.
2. **Run the device and live-account matrix:** interactive Google and email sign-in, verification-email delivery, password reset, Sign in with Apple, create team, invite + workspace code, 17-member team, multi-team isolation, non-coordinator finance denial, offline member reopen, coordinator online role gate, account deletion/reauthentication, QR scanner, film import/playback, optional MLX model download, VoiceOver and large text. The live REST smoke test covered only email/password workspace creation and chat.
3. **Capture App Store screenshots** at accepted iPhone and iPad sizes from the signed build. The 17 CI captures in `docs/screenshots/` are internal simulator evidence (iPhone 17 Pro, iOS 26.2, 1206×2622); the tab bar clearance is fixed in source and verified by the Robot Issue UI test, but still needs a physical-device check.
4. **Create the App Store Connect record:** bundle ID, SKU, primary language, privacy policy URL, support URL, category, age rating, pricing (free), availability, App Privacy answers matching the manifest, export compliance, review contact and seeded demo accounts. Fill the remaining `[FILL IN]` placeholders in `review-notes.md` outside the repository.
5. **Upload and test with TestFlight** before submitting for review. Run Xcode **Generate Privacy Report**, confirm all bundled SDK manifests, and verify App Store processing and a clean-device TestFlight install.
6. **Production hardening:** enable Firebase App Check for production. Migrate any legacy finance records out of `records` only if importing old 1.5 data.

## App Privacy answers draft

Declare these under **Data Linked to You**, purpose **App Functionality**, **not used for tracking**:

| App Store Connect category | Data type | Source in app |
|---|---|---|
| Contact Info | Name | Firebase Auth profile / roster |
| Contact Info | Email Address | Firebase Auth, invite records, roster invitation flow |
| Contact Info | Phone Number | Optional Firebase phone verification |
| Financial Info | Other Financial Info | Team budgets, ledger entries, purchase records |
| User Content | Emails or Text Messages | Team chat, announcements, message reports |
| User Content | Other User Content | Notes, tasks, scouting reports, robot issues, readiness, practice, meetings, part plan, design records, film markers |
| Identifiers | User ID | Firebase UID, membership index |

Also declare that the app does **not** collect data used to track you and has no third-party advertising. Film files selected for local review are processed on device and are not uploaded by the app. The local assistant processes prompts and selected facts on device; model files download from Hugging Face. Confirm the Xcode Privacy Report matches these answers before publishing them in App Store Connect.

## Existing evidence

- Live backend `wild-circuits-team-hub`: REST smoke test passed 2026-12-17 (unauthenticated read 403; verified email/password account created workspace, admin member, membership index; chat post + ordered query; cleanup). Rules redeployed 2026-12-17 with coordinator-only deletion of reported chat messages.
- CI run `50586177643` (commit `bac18cc`): all four jobs pass; 20 unit + 2 native integration + 10 UI smoke tests pass; both unsigned 2.0 (11) IPAs verified. The 17 screenshots remain from run `50231836590` because only Settings links changed in the UI.
- Firestore/Auth emulator suite: 176/176 tests pass (14 collaboration + 162 edge cases), including real email/password create-team, invite, join and rejoin flows, viewer denial and coordinator deletion for reported chat messages.
- Native collaboration test: covers report creation, coordinator removal of the reported message, disappearance from the reporter's chat listener, and closure of the open report.
- Static source audit: source manifest (79 files), privacy manifest, Info.plist, icon, rules markers, documentation and secret checks pass.
- Swift structural sanity: 66 Swift files checked.
- Known limits and field test checklist: `docs/known-limitations.md`, `docs/release.md`, `docs/signed-build.md`.
