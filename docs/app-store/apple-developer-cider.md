# Cider Grant and Apple Developer Handoff

Checked against [cider.hackclub.com](https://cider.hackclub.com/) and the `hackclub/cider-website` README on 2026-12-17. Cider is a Hack Club program that gives a $100 grant for an Apple Developer Program membership. Requirements can change; confirm them on the live site before applying.

## Cider requirements and current evidence

| Cider requirement | Team Hub status |
|---|---|
| Open-source, original, unique app in SwiftUI | Met: native SwiftUI app, MIT License in `LICENSE`, public repository `absingh-code/ftc-APP-Abhi`. |
| At least 40 hours and Hackatime logging | **User action:** the live site requires Hackatime to log progress while building. Track honestly; this repository does not contain or invent Hackatime hours. Add the shared Hackatime project link to the submission. |
| At least five unique screens | Met: 24 real 2.0 CI simulator screenshots in `docs/screenshots/` and 52 SwiftUI views in source. |
| At least three core features that work together | Met in source and CI build: match/scouting workspace, team chat and shared records, robot issues/readiness/practice, Operations/finance, any-team workspace creation with invite codes, local assistant. |
| Data management system | Met: Firebase Auth + Firestore with offline SwiftData projection and rules; live shared project `wild-circuits-team-hub`, smoke-tested through REST. |
| External API or advanced feature | Met: FTCScout competition API, on-device Apple Foundation Models / optional MLX assistant, camera/QR and film workflows in source. |
| Clean, user-friendly design | 2.0 CI captures and the design system in `docs/design-system.md`; Robot Issue tab bar clearance is fixed and verified; Home and Hub use the same inset, and iPad layout plus device verification still need work before App Store screenshots. |
| Demo, TestFlight and video | **User action:** submit the demo form, record a short demo video, post in `#ship`, and add the TestFlight link. The paid membership is active and build 2.0 (13) was uploaded to App Store Connect / TestFlight on 2026-12-24 (run `51501641803`); add the public TestFlight link once Apple finishes processing and the build is available to testers. |

## Cider submission steps (user actions)

1. Sign in with a Hack Club account and check eligibility on [cider.hackclub.com](https://cider.hackclub.com/) (the site lists high-school-age or younger participants).
2. Connect Hackatime to your editor, make sure the Team Hub hours are tracked under one project, and export the shared project link.
3. Submit the demo form: https://forms.hackclub.com/t/jALEZHqGE2us. Cider says they help get the demo on TestFlight.
4. Record a 1–3 minute demo video showing launch, sign-in, team creation/invite code, daily workspace screens, robot issue/readiness, practice, Operations, and chat. Use the 24 CI screenshots as a shot list.
5. Post the project in the Hack Club Slack `#ship` channel and copy the post URL.
6. Fork `hackclub/cider-website`, add `submissions/team-hub/README.md` using the template below, and open a pull request. Do not state Hackatime usage or hours you cannot show.

### Draft `submissions/team-hub/README.md`

```markdown
**Name**: Team Hub

**Description**: Team Hub is a native iOS workspace for FIRST Tech Challenge teams. It brings match-day briefings, scouting, team chat, robot issue and readiness logs, practice trials, an engineering notebook, and coordinator-only finance and operations into one app. Any verified account can create its own private team workspace and invite teammates with a code, without setting up Firebase. I built it for FTC teams like Wild Circuits 36611 so practice notes and competition decisions stay in one place instead of scattered chats and spreadsheets.

**GitHub URL**: https://github.com/absingh-code/ftc-APP-Abhi

**How did you build this**: I built the app in SwiftUI with SwiftData for the local projection, Firebase Authentication and Firestore for team sync, and XcodeGen for the project. I used GitHub Actions macOS runners to compile, test and build the unsigned app and to capture simulator screenshots. [Personalize this paragraph with your own build story and be honest about any tools you used.]

**Did you use Hakatime to log your progress?**: [Yes / No — answer truthfully and add your Hackatime project link]

**Testflight link**: [Add after a signed build is on TestFlight; Cider can help with this]
**How many users on testflight?**: [Fill in]

**Ship URL**: [Your Hack Club Slack #ship post URL]

**Video Demo URL**: [Your demo video URL]
```

## Apple Developer enrollment and signed build (after the Cider grant)

1. **Enroll in the Apple Developer Program** at https://developer.apple.com/programs/enroll/ with the Apple ID that has two-factor authentication enabled. Apple requires your legal name, address and (for Organization enrollment) a D-U-N-S number. Enrollment costs $99/year; the Cider grant is $100. Check Apple's age and entity rules for your situation; a parent, guardian, teacher or Hack Club mentor may need to help with Organization enrollment.
2. **Note the 10-character Team ID** on the membership page. Keep the bundle ID `com.wildcircuits36611.teamhub`; the embedded Firebase iOS app and Google URL scheme belong to it.
3. **Enable Sign in with Apple** on the App ID in Apple Developer → Certificates, Identifiers & Profiles. Regenerate or create a provisioning profile and a distribution certificate. On a Mac, open `FTCTeamHub.xcodeproj` with `FTCTEAMHUB_APPLE_TEAM_ID` set and use automatic signing.
4. **Configure the Firebase Apple provider:** create an Apple Services ID and key, enable Apple in Firebase Authentication → Sign-in method, and add the OAuth code-flow fields needed for `revokeToken`. The live client plist and Google callback are already tracked in `Resources/`, so local builds need no Firebase setup.
5. **Build, sign and upload:** follow `docs/signed-build.md`. Confirm the signed archive's entitlements include `com.apple.developer.applesignin` and that `codesign` verification passes. Upload to App Store Connect / TestFlight.
6. **Test on a device:** interactive Google and Apple sign-in, email verification, password reset, create team, invite and join with a code, finance denial for non-coordinators, account deletion with reauthentication, offline reopen, QR scanner, film import, MLX download, VoiceOver and large text, and iPad layout.
7. **Prepare the App Store record:** enter the seeded demo accounts only in App Store Connect (never commit credentials), complete App Privacy answers and age rating, run Xcode **Generate Privacy Report** if you want to compare SDK manifests, enable App Check, and submit the signed build for review.

## Current blockers owned by this repository vs. the user

- **Repository/CI side done:** live backend, rules/index override, SwiftData timestamp fix, Accessibility XXXL sign-in fix, passing CI build/tests, verified unsigned 2.0 IPAs, 2.0 simulator screenshots, privacy manifest and App Store docs, and the signed 2.0 (13) upload to App Store Connect (run `51501641803`, commit `7323020`, 2026-12-24). The tab bar clearance and no-setup Firebase config are fixed in source and CI.
- **User/platform side required:** Hackatime hours, Cider demo form, demo video, `#ship` post and Cider PR; TestFlight link and tester install of build 2.0 (13); Sign in with Apple Firebase provider; App Store Connect listing, screenshot upload, device tests and App Review.
