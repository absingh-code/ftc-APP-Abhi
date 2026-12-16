# App Store Readiness Audit — Team Hub 2.0

**Audit date:** 2026-12-16
**Source version:** 2.0 (11), bundle ID `com.wildcircuits36611.teamhub`
**Audited by:** source, rules, tests, and asset review on Windows (no Xcode or Apple services available)

## Verdict

**Not ready to submit yet.** Source-level submission blockers found in this audit were fixed in the repository, but the app still needs the macOS build, signing, live backend, device tests, App Store screenshots, and App Store Connect record described below. Do not submit the existing 1.5 IPAs as 2.0: they do not contain the 2.0 features, the account lifecycle work, or the App Store metadata files added here.

The 2.0 source has **174/174 passing Firestore/Auth emulator tests** and passes the static audit and Swift structural checks. Those checks do not compile SwiftUI, launch the app, or prove a live backend. Treat the source as prepared for a Mac verification pass, not as a submitted build.

## Source fixes completed in this pass

| Gap found | Fix in this repository | Verification |
|---|---|---|
| App target had no privacy manifest | Added `Resources/PrivacyInfo.xcprivacy` with tracking disabled, seven collected-data declarations linked to the user for App Functionality, and required-reason APIs `UserDefaults` (`CA92.1`) and Disk Space (`E174.1`) | `static-audit.py` parses and checks the manifest; plist parses with Python `plistlib` |
| No export-compliance declaration | Added `ITSAppUsesNonExemptEncryption = false` to `Resources/Info.plist` for the app's standard exempt encryption (HTTPS/TLS through Apple and Firebase SDKs) | `static-audit.py` checks the key; still confirm the answer in App Store Connect |
| App Store privacy/support text absent | Added `docs/app-store/privacy-policy.md`, `support.md`, `app-store-listing.md`, `review-notes.md`, and this audit | Files are linked from Settings and checked by the static audit |
| No in-app privacy/support entry point | Settings now links to Privacy Policy, Support, and the new issue tracker | Source review; needs Xcode build/UI check on Mac |
| App icon compliance not checked | Confirmed the 1024×1024 icon is opaque RGB PNG with no alpha channel; audit now checks it | PNG header check and `static-audit.py` |
| Audit assumed `HEAD` stays on the 1.5 release commit | Audit now requires the 1.5 artifact commit in `release/commit.txt`, and accepts a newer `HEAD` only when the 1.5 release commit is an ancestor | Audit self-test and run on the new history |

## App Review Guidelines cross-check

| Guideline area | Status | Evidence and remaining action |
|---|---|---|
| **1.2 User-generated content** | Source present; review risk | Private team workspaces, role-gated membership, message reporting (`Report Message`), team-lead report review, revocation, and admin promotion exist. The app is invitation-only and has no public feed. Add the Support link (present) and explain team moderation in App Review Notes. Verify report/review flows on device. |
| **2.1 App completeness / crashes** | **Blocked** | No 2.0 compile, archive, simulator run, or device run exists. Run `xcodegen`, build, tests, and a live-account smoke test on macOS first. |
| **2.3 Accurate metadata** | Draft ready; **not submitted** | Draft name, subtitle, description, keywords, category, and disclaimers are in `app-store-listing.md`. Do not claim FIRST affiliation. Capture real 2.0 screenshots; existing 17 screenshots are from 1.5 on iPhone 17 Pro only. |
| **2.5.1 Public APIs / software requirements** | Pass at source level | Standard SwiftUI, SwiftData, Firebase, GoogleSignIn, Sign in with Apple, AVFoundation, Vision/MLX packages only. No private APIs found. |
| **3.1.1 In-app purchase** | Not applicable | App is free; no digital goods are sold and no external purchase links exist. Team budget/ledger entries are bookkeeping records, not payments or donations. |
| **4.2 Minimum functionality** | Pass at source level | Real match-day, scouting, chat, engineering, Operations, film and local assistant features; backend required. Verify on device. |
| **4.8 Login services** | Source present; **verify on signed build** | Google Sign-In and email/password are offered, so Sign in with Apple is included using `SignInWithAppleButton`. `project.yml` and both entitlements enable `com.apple.developer.applesignin`. The unsigned IPA cannot use the capability. Enable the capability on the App ID, regenerate the profile, and test a real Apple sign-in. |
| **5.1.1 Collection and use** | Source/docs aligned; **URLs live-verified** | Privacy policy and support docs exist at live URLs: `https://github.com/absingh-code/ftc-engineering-portfolio/blob/main/docs/app-store/privacy-policy.md` and `https://github.com/absingh-code/ftc-engineering-portfolio/blob/main/docs/app-store/support.md` (both returned HTTP 200 in a signed-out check on 2026-12-16). App Store Connect privacy answers must match `PrivacyInfo.xcprivacy` and the policy. |
| **5.1.1(v) Account deletion** | Source present; **must test live** | In-app **Settings → Delete Account** supports reauthentication, sole-admin handoff, invite cancellation, Firebase user deletion, local cleanup and retry journal. Team-owned records and inactive display names remain as disclosed in the policy. Test with Google, email/password, and Apple accounts on a signed build. |
| **5.1.2 Data use and tracking** | Pass at source level | No ads, analytics, or tracking SDKs; no App Tracking Transparency prompt is needed; `NSPrivacyTracking = false`. Local assistant processing stays on device; only the open-model download contacts Hugging Face. Film files stay on device. Verify the Xcode privacy report against the manifest. |
| **5.1.4 Kids Category / children's privacy** | Policy ready | Do not select the Kids Category or Made for Kids. Policy states the app is for FTC teams and is not directed to children under 13 without parent/guardian/mentor supervision. Complete the age-rating questionnaire in App Store Connect. |
| **5.1.5 Location** | Not applicable | No location APIs or location permission strings. |
| **Export compliance** | Source key added | `ITSAppUsesNonExemptEncryption = false` in `Info.plist`. Confirm in App Store Connect that only exempt standard encryption is used; if you add non-exempt encryption later, update this and file the required documentation. |
| **Privacy manifest / required reason APIs** | Source fixed; **verify archive** | App manifest added. Firebase and GoogleSignIn SDKs ship their own privacy manifests; after archiving on Mac, use **Generate Privacy Report** and verify all bundled SDK manifests and required-reason reasons. Required reasons declared: `UserDefaults` `CA92.1`, Disk Space `E174.1`. |
| **App icon** | Pass | 1024×1024 opaque RGB PNG in the single-size iOS app icon set. |
| **iPad support** | Source configured; **screenshots/tests needed** | `TARGETED_DEVICE_FAMILY = "1,2"` and all iPad orientations are declared. App Store requires iPad screenshots and iPad review still needs layout testing. If iPad layout cannot be tested before submission, temporarily set the target to iPhone only and remove the iPad screenshot requirement. |

## Blocking work before submitting

The repository is live at `https://github.com/absingh-code/ftc-engineering-portfolio`, and its Privacy Policy, Support and issue URLs returned HTTP 200 in a signed-out check on 2026-12-16. Remaining blockers:

1. **Deploy the backend to a production Firebase project**: register iOS app `com.wildcircuits36611.teamhub`, configure Google/Email/Apple providers (and optional Phone), deploy `firestore.rules` and `firestore.indexes.json`, enable App Check, and verify Firestore security rules in production mode. Migrate any legacy finance records out of `records`.
2. **Build 2.0 on macOS with Xcode 26.6 or 27.1**: run `python3 scripts/configure-firebase.py`, `xcodegen generate`, unit tests, native collaboration tests, and UI smoke tests. Fix compile or layout failures. The 2.0 source has never been compiled.
3. **Sign and archive** with the paid Apple Developer team, Sign in with Apple capability, and a matching distribution profile. Confirm `codesign -d --entitlements :-` includes `com.apple.developer.applesignin`.
4. **Run the device and TestFlight matrix**: Google/email/Apple sign-in, verification, create team, invite + workspace code, 17-member team, multi-team isolation, non-coordinator finance denial, offline member reopen, coordinator online role gate, account deletion, QR scanner, film import, MLX model download, VoiceOver/large text.
5. **Capture 2.0 App Store screenshots** at accepted iPhone and iPad sizes. The 17 CI screenshots in `docs/screenshots/` are 1.5 internal simulator captures (1206×2622, one device); they are portfolio evidence, not a complete App Store screenshot set.
6. **Create the App Store Connect record**: bundle ID, SKU, primary language, privacy policy URL, support URL, category, age rating, pricing (free), availability, App Privacy answers matching the manifest, export compliance, review contact and demo reviewer account. Add the reviewer notes from `review-notes.md`.
7. **Upload and test with TestFlight** before submitting for review. Confirm App Store processing, privacy report, and TestFlight install on a clean device.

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

- Firestore/Auth emulator suite: 174/174 tests pass (14 collaboration + 160 edge cases).
- Static source audit: source manifest, privacy manifest, Info.plist, icon, rules markers, documentation and secret checks pass.
- Swift structural sanity: 66 Swift files checked.
- Known limits and field test checklist: `docs/known-limitations.md`, `docs/release.md`, `docs/signed-build.md`.
