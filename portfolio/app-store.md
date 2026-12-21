# App Store Readiness Summary

**Verdict: not ready to submit yet.** The 2.0 app now compiles and passes CI tests, the live shared backend `wild-circuits-team-hub` is smoke-tested, and two unsigned 2.0 (11) IPAs are built and verified. Paid Apple Developer signing, the Apple capability/provider, live device/account tests, submission screenshots and the App Store Connect record remain.

## Verified since the first audit (2026-12-17 to 2026-12-20)

- Repository links: the repo is now `absingh-code/ftc-APP-Abhi` (old links redirect). Privacy Policy, Support and issue URLs returned HTTP 200 in a signed-out check on 2026-12-20, and Settings links use the new repository.
- Onboarding edge cases (commit `bac18cc`): team creation validates the 80-character rule limit on Unicode scalars and clarifies connectivity errors. Invite acceptance validates the role, keeps an active member's current role, refuses to switch to another existing team, maps offline/expired/used errors and opens the newly joined team. Emulator tests now cover real Auth email/password setup, invite, join, unverified denial, no role downgrade, revoke, re-invite and rejoin (176/176 total).
- Live shared backend `wild-circuits-team-hub`: Firebase iOS app for `com.wildcircuits36611.teamhub`, Email/Password and Google providers enabled, authorized domains, Firestore Native `(default)` in `nam5`, deployed rules and `records.data` index override. The Firestore API rejected the former `messages` composite index as unnecessary, so it was removed. Rules were redeployed on 2026-12-17 with coordinator-only deletion for reported chat messages. A REST smoke test passed: unauthenticated read returned 403; a verified email/password account created a workspace, admin member and membership index; it posted and queried chat; all test data was deleted.
- CI run `50586177643` (commit `bac18cc`): all four jobs pass (`firebase`, `ipa`, `film-ipa`, `simulator`); 20 unit + 2 native integration + 10 UI smoke tests and 176/176 emulator tests pass; both unsigned 2.0 (11) IPAs were verified with the live plist, Google URL scheme, privacy manifest, export-compliance key and matching `sha256.txt`. Earlier run `50231836590` produced the 17 screenshots.
- Quality and moderation fixes: the SwiftData stored field `updated` was renamed to `updatedAt` with a migration hint on all nine models (SwiftData returned Jan 1, 2001 for fetched values), with a round-trip regression test; the computed `updated` aliases were removed, all call sites use `updatedAt`, and the static audit rejects stored fields named `updated`. Team leads can remove reported chat messages with a required review note, open-report closure and a coordinator-only Firestore delete rule, covered by emulator and native integration tests. The Accessibility XXXL sign-in layout was fixed; UI test scrolling was stabilized; the artificial launch overlay was removed; and Mute/Unmute was relabeled Block/Unblock.
- 17 real 2.0 simulator captures are in `docs/screenshots/` (iPhone 17 Pro, iOS 26.2, run `50231836590`; only Settings links changed later).
- Published repository and App Store docs: Privacy Policy, Support and issue URLs returned HTTP 200 on 2026-12-20 after the repository rename. `Resources/PrivacyInfo.xcprivacy` (tracking off, seven linked data types, `UserDefaults` `CA92.1`, Disk Space `E174.1`), `ITSAppUsesNonExemptEncryption = false`, the listing draft, review notes and opaque 1024 icon check are in place.

## Still blocking submission

1. Join the Apple Developer Program (for example through the Hack Club Cider grant). Enable Sign in with Apple on App ID `com.wildcircuits36611.teamhub`, configure the Firebase Apple provider (Services ID + OAuth code flow) and create a signed archive with the capability.
2. Run the signed live-account and device matrix: interactive Google/Apple/email sign-in, verification-email delivery, password reset, create team, invite + workspace code, 17-member team, multi-team isolation, finance denial, report/block/remove moderation, offline member/coordinator paths, account deletion/reauthentication, camera/QR, film import, MLX download, VoiceOver, large text and iPad.
3. Verify the new iOS 26 tab bar clearance on a signed physical device.
4. Capture accepted iPhone and iPad App Store screenshots from the signed build; the 17 CI captures are internal simulator evidence only.
5. Complete the App Store Connect record, age rating, App Privacy answers, export compliance, review notes, seeded demo accounts and TestFlight clean-device test; run Xcode **Generate Privacy Report**.
6. Enable Firebase App Check for production. Migrate legacy finance records only if importing old `records` data.

Read the full audit: [`../docs/app-store/README.md`](../docs/app-store/README.md).
