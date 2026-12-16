# App Store Readiness Summary

**Verdict: not ready to submit yet.** Source-level blockers found in this pass are fixed; build, live backend, device tests, App Store screenshots and App Store Connect setup remain.

## Fixed and published

- Published the repository at `https://github.com/absingh-code/ftc-engineering-portfolio` (`main` and 5 tags). The Privacy Policy, Support and issue pages returned HTTP 200 on 2026-12-16.
- Added `Resources/PrivacyInfo.xcprivacy`: tracking disabled; seven linked data types (Name, Email Address, Phone Number, User ID, Other Financial Info, Emails or Text Messages, Other User Content) for App Functionality; required-reason APIs `UserDefaults` `CA92.1` and Disk Space `E174.1`.
- Added `ITSAppUsesNonExemptEncryption = false` to `Resources/Info.plist`.
- Added Settings links to the Privacy Policy, Support and issue tracker.
- Added `docs/app-store/README.md` (App Review guideline audit), `privacy-policy.md`, `support.md`, `app-store-listing.md` and `review-notes.md`.
- Confirmed the 1024×1024 app icon is an opaque RGB PNG without alpha; the static audit now checks it.
- Updated the static audit to check the privacy manifest, export key, app icon opacity, App Store docs and release-commit ancestry.

## Still blocking submission

1. Compile 2.0 on macOS/Xcode (never compiled), run unit/UI/live tests and fix any build or layout issues.
2. Deploy production Firebase project, rules and indexes; configure Google, Email, Apple (and optional phone) providers; test against live accounts.
3. Produce a signed archive with Sign in with Apple capability and confirm entitlements.
4. Run device/TestFlight matrix including account deletion, roles, finance denial, offline behavior, camera, film and optional MLX download.
5. Capture 2.0 App Store screenshots for required iPhone and iPad sizes. Existing 17 captures are 1.5 iPhone 17 Pro simulator evidence only.
6. Complete App Store Connect record, age rating, App Privacy answers, export compliance, review notes and demo reviewer account.
7. Run Xcode **Generate Privacy Report** and confirm all bundled SDK manifests match the declarations.
8. Add Firebase App Check for production.
9. Migrate any legacy finance records in `records` before production use.

Read the full audit: [`../docs/app-store/README.md`](../docs/app-store/README.md).
