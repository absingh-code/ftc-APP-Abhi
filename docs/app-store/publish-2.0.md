# Publish Team Hub 2.0 — start page

**Updated:** 2026-12-26
**App:** Team Hub / App Store name `FTC Workspace` · version **2.0** · build **2.0 (16)** · bundle ID `com.wildcircuits36611.teamhub`
**Only path:** archive and upload in Xcode on the Mac, then finish in App Store Connect. Follow the beginner guide [`publish-2.0-mac.md`](publish-2.0-mac.md). It has all 24 steps, plain-word explanations, exact clicks, what you should see and failure fixes.
**The GitHub Actions build route is not used.** Do not start run 6 and do not click **Re-run failed jobs** or **Run workflow**: Apple rejects two uploads with the same build number.

## Where we are now (do not repeat these)

- Paid Apple Developer Program membership is active (Team ID `63A8R325TS`).
- App ID `com.wildcircuits36611.teamhub` has Sign in with Apple. Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key exist.
- The App Store Connect app record exists for `com.wildcircuits36611.teamhub` (builds 13, 14 and 15 uploaded). Do not submit build 15 for version 2.0.
- Builds **2.0 (13)**, **2.0 (14)** and **2.0 (15)** were built, signed and uploaded by GitHub Actions. **GitHub Actions is not used for build 16.** Run 6 never uploaded anything.
- The live Firebase backend `wild-circuits-team-hub` has Email/Password and Google sign-in, the 2026-12-24 security-pass Firestore rules and the index override.
- The app has its privacy manifest, `ITSAppUsesNonExemptEncryption = false`, bundled in-app legal documents and in-app account deletion.
- 30 App Store screenshots (10 per device) are ready in `docs/app-store/screenshots/`.
- Listing text, App Privacy answers, age rating answers, review notes and demo-account steps are written and checked.

## What is still to do

Follow [`publish-2.0-mac.md`](publish-2.0-mac.md) from Step 1 to Step 24:

- **Part 1 (on the Mac in Xcode):** install Xcode, the Mac tools and XcodeGen, sign in with the Apple ID for team `63A8R325TS`, archive and upload build **2.0 (16)**. It ends at **"Upload succeeded."**
- **Part 2 (App Store Connect, while Apple processes the build):** legal links, Firebase Apple sign-in, App Information, version 2.0 page, screenshots, age rating, App Privacy, pricing and availability with Vision Pro off.
- **Part 3 (TestFlight on iPhone and iPad):** confirm **2.0 (16)**, create the `Review Admin` and `Review Viewer` demo accounts, App Review Information and Notes, rehearse.
- **Part 4:** submit, wait for App Review (usually **24–48 hours**), then click **Release This Version**.

## Do not do these

- Do not start GitHub Actions run 6, do not click **Re-run failed jobs**, and do not click **Run workflow**. GitHub Actions is not used for build 16.
- Do not upload build 16 twice. Apple rejects two uploads with the same build number.
- Do not submit build 2.0 (15); it lacks the security-pass fixes.
- Do not put real emails, passwords, phone numbers or the workspace code in this repository, issues, screenshots or chat.
- Do not delete the demo accounts, the demo workspace or the Viewer membership until Apple finishes the review.

## Where the details live

| Need | Read |
|---|---|
| Beginner guide: plain-word terms, exact Xcode clicks, failure fixes | [`publish-2.0-mac.md`](publish-2.0-mac.md) |
| Exact answers for every listing field + full demo-account walkthrough | [`app-store-connect-listing.md`](app-store-connect-listing.md) |
| Copy-paste review notes block, full App Privacy tables, legal text | [`APP_STORE_SUBMISSION_GUIDE.md`](../../APP_STORE_SUBMISSION_GUIDE.md) |
| Name, subtitle, description, keywords | [`app-store-listing.md`](app-store-listing.md) |
| Detailed test plan and device checklist | [`submission-runbook.md`](submission-runbook.md) |
| Screenshot files and provenance | [`screenshots/README.md`](screenshots/README.md) |
