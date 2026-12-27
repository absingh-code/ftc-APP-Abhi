# Publish Team Hub 2.0 — start page

**Updated:** 2026-12-27
**App:** Team Hub / App Store name `FTC Workspace` · version **2.0** · build **2.0 (16)** · bundle ID `com.wildcircuits36611.teamhub`
**Only path:** archive and upload in Xcode on the Mac, then finish in App Store Connect. Follow the beginner guide [`publish-2.0-mac.md`](publish-2.0-mac.md). It has all 24 steps, plain-word explanations, exact clicks, what you should see and failure fixes.
**The GitHub Actions build route is not used.** Do not start run 6 and do not click **Re-run failed jobs** or **Run workflow**: Apple rejects two uploads with the same build number.

## Where we are now (do not repeat these)

- Paid Apple Developer Program membership is active (Team ID `63A8R325TS`).
- App ID `com.wildcircuits36611.teamhub` has Sign in with Apple. Services ID `com.wildcircuits36611.teamhub.web` and the Sign in with Apple key exist.
- The App Store Connect app record exists for `com.wildcircuits36611.teamhub`. Builds 13, 14 and 15 were uploaded earlier by GitHub Actions. Do not submit build 15 for version 2.0.
- **Build 2.0 (16)** was archived and uploaded in Xcode 27.3 on the Mac on 2026-12-26. Xcode showed five "Upload Symbols Failed" dialogs (missing dSYM files for Firebase frameworks). They are non-blocking warnings; ignore them and never upload build 16 again. Build 16 is attached to the version **2.0** page, so Apple finished processing it. GitHub Actions is not used for build 16; run 6 never uploaded anything.
- The live Firebase backend `wild-circuits-team-hub` has Email/Password, Google and Apple sign-in. The 2026-12-24 security-pass Firestore rules and the index override are live. The owner confirmed that Sign in with Apple works on build 16.
- The app has its privacy manifest, `ITSAppUsesNonExemptEncryption = false`, bundled in-app legal documents and in-app account deletion.
- 30 App Store screenshots (10 per device) are ready in `docs/app-store/screenshots/`.
- **Steps 10–17 are done in App Store Connect** (owner confirmed 2026-12-27): legal links checked, App Information, version 2.0 page (plain-text description, keywords, Support URL, copyright, build **2.0 (16)**, manual release), screenshots, age rating 13+, App Privacy published, pricing Free, all countries, Vision Pro off.

## What is still to do

Follow [`publish-2.0-mac.md`](publish-2.0-mac.md) from Step 18 to Step 24:

- **Part 1 (on the Mac in Xcode):** done. Build **2.0 (16)** is uploaded.
- **Part 2 (App Store Connect):** Steps 10–17 are done.
- **Part 3 (TestFlight on iPhone and iPad):** confirm **2.0 (16)** in TestFlight and answer Missing Compliance if shown; add yourself to an Internal Testing group and install build 16 on the iPhone and iPad; create the `Review Admin` account and seed `Wild Circuits Reviewer Demo`; invite and create `Review Viewer` and check the limits; fill App Review Information and Notes; rehearse on both devices.
- **Part 4:** open version **2.0** → **Add for Review** (status **Ready for Review**) → in the **Draft Submission** panel click **Submit for Review** (status **Waiting for Review**). Apple review usually takes **24–48 hours**. After approval the status is **Pending Developer Release**: click **Release This Version** → confirm → **Processing for Distribution** (the app usually appears on the App Store within 24 hours).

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
