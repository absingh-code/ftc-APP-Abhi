# App Store Readiness Summary

**Verdict: not ready to submit yet.** Source-level blockers found in this pass are fixed; build, live backend, device tests, App Store screenshots and App Store Connect setup remain.

## Fixed in source at this merge

- Added `Resources/PrivacyInfo.xcprivacy`: tracking disabled; seven linked data types (Name, Email Address, Phone Number, User ID, Other Financial Info, Emails or Text Messages, Other User Content) for App Functionality; required-reason APIs `UserDefaults` `CA92.1` and Disk Space `E174.1`.
- Added `ITSAppUsesNonExemptEncryption = false` to `Resources/Info.plist`.
- Added Settings links to the Privacy Policy, Support and issue tracker.
- Added `docs/app-store/README.md` (App Review guideline audit), `privacy-policy.md`, `support.md`, `app-store-listing.md` and `review-notes.md`.
- Confirmed the 1024×1024 app icon is an opaque RGB PNG without alpha; the static audit now checks it.
- Updated the static audit to check the privacy manifest, export key, app icon opacity, App Store docs and release-commit ancestry.

## Still blocking submission

1. Push this repository so the privacy/support URLs in `docs/app-store/app-store-listing.md` become public, or update them to the final URLs.
2. Compile 2.0 on macOS/Xcode (never compiled), run unit/UI/live tests and fix any build or layout issues.
3. Deploy production Firebase project, rules and indexes; configure Google, Email, Apple (and optional phone) providers; test against live accounts.
4. Produce a signed archive with Sign in with Apple capability and confirm entitlements.
5. Run device/TestFlight matrix including account deletion, roles, finance denial, offline behavior, camera, film and optional MLX download.
6. Capture 2.0 App Store screenshots for required iPhone and iPad sizes. Existing 17 captures are 1.5 iPhone 17 Pro simulator evidence only.
7. Complete App Store Connect record, age rating, App Privacy answers, export compliance, review notes and demo reviewer account.
8. Run Xcode **Generate Privacy Report** and confirm all bundled SDK manifests match the declarations.
9. Add Firebase App Check for production.
10. Migrate any legacy finance records in `records` before production use.

Read the full audit: [`../docs/app-store/README.md`](../docs/app-store/README.md).
