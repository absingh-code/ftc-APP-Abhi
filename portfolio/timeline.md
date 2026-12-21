# Timeline — From First Prototype to Team Hub 2.0

All dates are 2026 author dates. Commit IDs point to the history preserved in this repository. Native and prototype IDs match upstream; classic-app IDs from `4da0966` onward are sanitized to redact a leaked Gemini API key (see `archive/README.md`). Screenshots in `docs/screenshots/` are the 23 real CI captures from the 2.0 (11) build; earlier eras, the prototype and the classic app have no captured UI screenshots in the upstream repositories. See [screenshots.md](screenshots.md) for the full, honest coverage matrix.

## Era 1 — First prototype (Sep 5–12): `FTC-wildcircuits/FTC-2026-2027`

**Sep 5 — initial commits (`9cd210f` …).** The project starts with an app entry point, dependency injection, SwiftData models, an FTCScout API client, auth/sync backend services, a scouting form, tasks, an engineering notebook, ideas with upvotes and comments, an activity feed and an unsigned IPA workflow. Key commits: `9cd210f` Create build-ipa.yml, `508d27f` Implement app entry point with dependency injection, `32a38af` Create FTCScoutAPIClient.swift, `b1b01e8` Implement ScoutingTabView with MVVM architecture.

**Sep 6–11 — persistence and sync build-out.** SwiftData models, tracked teams, Keychain session persistence, AuthenticationManager, live data, task/notebook/idea sync, battery/checklist/inventory sync and preview support are added. The app shifts from static screens to a synced local database. Key commits: `7433fd8` Create TrackedTeam model, `2870fc0` Implement KeychainService for user session persistence, `fffe8f1` Configure Firebase and add sync service to app, `030ce31` Implement sync for Battery, ChecklistRun, and InventoryItem.

**Sep 12 — mature prototype tip on `main` (`4aa3c13`, 122 commits).** Notebook PDF export, full notebook sync, launch screen polish, app icon rename, dashboard search button, chat/team/login fixes and reset-flow fixes complete the first prototype line. Key commits: `add56c5` Implement full notebook PDF export and sync updates, `917d5f3` Rename generated-image (7) (1).png to ftc-team-hub-app-icon.png, `4aa3c13` Update SecretResetTrigger.swift.

## Era 2 — Parallel HIG refresh and desktop snapshot (Sep 27–Oct 5)

**Sep 27 — HIG revamp branch (`06d072c`).** A parallel branch (`aabheer/ios-hig-command-center-revamp`, also mirrored as `absingh-code-ftc-team-app-revamp`) adds nine commits: a 2026–27 season experience, sign-in and dark-mode readability, native credential flow, readiness checklists, cloud sync backfill, sync preference and sideload notes. Preserved under `archive/ftc-2026-2027-hig-revamp/`.

**Sep 27 — desktop snapshot branch starts (`34febbf` → `a2996fa`).** The `build-desktop-snapshot-20260927` branch refreshes the visual system, polishes navigation, fixes Swift compile errors and accessibility/toolbars, fixes the launch screen storyboard, supports all iPad orientations, verifies an Xcode 26 simulator build and removes App Intents metadata warnings. Tip: `a2996fa` Disable unused App Intents metadata extraction (137 reachable commits). Preserved under `archive/ftc-2026-2027/`.

## Era 3 — Classic app continuation (Oct 10): `absingh-code/app`

**Oct 10 — 34 commits from `926258f` to `277ea1d`.** This line replaces local password checks with Firebase Authentication, adds Google Sign-In (including callback handling and OAuth client configuration), membership-gated Firestore rules, removes synced credential hashes, and moves the Gemini API key out of source into the Keychain. It also adds a fresh data store, season calendar events with Firestore sync, a floating FTC AI button and a one-time local/cloud wipe service.

Representative commits: `2e4ae57` Replace local password checks with Firebase Authentication, `10b08d2` Add Google sign-in and Firebase account UI, `38d6965` Add membership-gated Firestore security rules, `05ed4dc` Remove embedded Gemini key and store user key in Keychain, `df17f0d` Firebase: seasonEvents collection, rules, cloud wipe guide, sync, `277ea1d` Skip users/teamMembers in cloud wipe. Preserved under `archive/app-v1/`.

The classic-app commit IDs shown here are the sanitized history archived in this repository; upstream tip `8cbc0a1` maps to `277ea1d` (same tree). Upstream commits `6451ab9`..`eceb86f` contained a leaked Gemini API key; the archived history replaces it with `REDACTED_GEMINI_API_KEY`, and the key was verified invalid on 2026-12-17 (HTTP 401 from the Gemini API).

This cloud Gemini assistant is **not** in the current app. The native revamp replaced it with the on-device-only Local Assistant documented in `docs/assistant.md`.

## Era 4 — Native revamp begins (Oct 9–Nov 24): `absingh-code/FTCTeamHub`

**Oct 9 — initial native revamp (`c9c98b1`).** A new native SwiftUI repository begins while the classic app line wraps up.

**Nov 19 — build and core workspace.** Reproducible unsigned iOS build and GitHub Actions (`0f9377b`), Wild Circuits competition/team workspace (`aea2e37`), Team Hub icon and simulator verification (`fb43cd1`), SwiftData timestamp initialization (`cc7aaf1`), and comparison/rank fixes (`9aa2fce`).

**Nov 24 — Firebase collaboration and verification.** Native workspace connects to Firebase team membership and shared records (`6ccbe33`), event scouting and stock history (`99d2d05`), legacy exports and competition screens (`ce0f721`), a native emulator workspace exercise (`f7dd5e9`) and an iOS 26.2 runtime run (`84a2094`).

## Era 5 — Match-day and account hardening (Nov 29)

**Nov 29 — breadth and hardening sprint.** Match-day dashboard and account-private watchlist (`572d0ba`); email verification and 12-hour offline workspace reopen (`1cba084`); event packets, optional phone linking and local film workflows (`579e522`); practice trials, linked repairs and alliance shortlist (`f709917`); internal scrimmages (`f6b7ea5`); scoped moderation, season handoff and release setup (`a95a17c`); offline preparation and scoped restoration (`941f0aa`); iOS 27 film path and practice smoke test (`d8c498f`); emulator loopback and accessibility fixes (`3c281b9`, `396a40f`, `69fe158`, `cdfd1d5`, `c53eb04`); CI listener diagnostics and retry (`d6b0e35`, `bff3be9`, `b19a45a`); bundle ID alignment (`4f237a2`); merged PRs #4, #5 and #6.

## Era 6 — Features, local assistant and MLX (Nov 30)

**Nov 30 — 13 commits.** Branded cold-launch sequence (`8bd7d63`, `a62761b`); inventory QR label generation and scanning (`d10a4aa`); full-season event overview and shared team calendar (`8ae6697`); local team data answers and simpler invitations (`96081b8`); one-tap verified invite acceptance and upcoming competitions (`f3169ef`); optional MLX on-device text inference, workspace search and inventory insights (`baaac26`); MLX package/API fixes and CI pinning (`0ae735e`, `9b50d5c`, `ec88600`).

## Era 7 — Beta 7–10 and the 1.5 (10) release (Dec 1–4)

- **Dec 1 — Beta 7 (`145aff2`):** direct verified compact model downloads, recovery controls and native launch polish.
- **Dec 1 — Beta 8 (`6c51817`):** verification transitions, cooldowns, camera permissions and regression tests.
- **Dec 2 — Beta 9 (`8a1f3b3`, `e3d8896`, `07d2d1a`):** OLED design system, robot readiness and CAD, sprint board, pit battery logs, scout ergonomics, engineering navigation smoke test, error-state shadowing fix.
- **Dec 4 — Beta 10 (`9d8f5af`, `bc05ca7`):** native monochrome palette, evidence-linked alliance picklist, battery status, engineering quick log and expanded Hub smoke-test scrolling.
- **Release evidence:** CI run `47477616515` built the verified unsigned `1.5 (10)` IPA with Xcode 27.1 and an Xcode 26.6 compatibility IPA. The 17 1.5 simulator screenshots from commit `bc05ca7` were later replaced in `docs/screenshots/` by the 2.0 redesign captures. See `docs/release-report.md` and `release/README.md`.

## Era 8 — Account lifecycle and App Store preparation (source work after 1.5)

After the 1.5 archive, the source adds Sign in with Apple (official button, hashed nonce exchange, entitlement files), provider-aware reauthentication, in-app **Delete Account** with sole-administrator handoff, active-invite cancellation for unaided teams, a durable local-cleanup retry journal, Apple token revocation through Firebase, and rules coverage for Apple claims and role-normalized departure. `docs/account-lifecycle.md` records the exact behavior and limitations.

These changes are **not** in the 1.5 IPA. They require a signed 2.0 build with the Apple capability and Firebase Apple provider configured.

## Era 9 — Team Hub 2.0 source (Dec 15–16)

The final 2.0 source commit (`c1553ce`) adds:

- **Operations:** budget categories, ledger with integer-cent USD arithmetic, approved commitments and partial payments, purchase requests with received-expense action, part plan by robot revision with shortage cost, and meetings with agenda/minutes/decisions/follow-up task.
- **Coordinator-only finance privacy:** finance kinds (`budget`, `financeEntry`, `purchase`) move to `financeRecords`, readable/writable only by active administrators and mentors. Non-coordinators do not start that listener; cached finance data, snapshot entries and queued finance writes are purged fail-closed; coordinator workspaces require an online role check; Team Handoff exports finance and deduplicates IDs.
- **Any-team onboarding:** any verified account atomically creates a workspace, first admin member and membership index; existing workspace IDs cannot be claimed. Email-bound invites support `member`, `scout` and `viewer` with a workspace code; admins can promote an active teammate to admin from Roster.
- **Console UI:** compressed match block, grouped Hub directory and editorial Operations screens.
- **Verification:** 160 new edge-case emulator tests in `firebase/edge-cases.test.mjs` plus 14 collaboration tests = **174/174 passing**, covering real Auth emulator Google sessions, team creation, invites/wrong email/roles, a 17-member team, multi-team isolation, finance denial for non-coordinators/outsiders, validation bounds, approver preservation, part plan/meeting roles and restore routing.
- **App Store readiness:** `Resources/PrivacyInfo.xcprivacy` (tracking disabled, seven linked data types, `UserDefaults` `CA92.1` and Disk Space `E174.1`), `ITSAppUsesNonExemptEncryption = false`, privacy policy, support page, listing draft, review notes, Settings privacy/support links, opaque icon check and expanded static audit.
- **Verdict at the time:** 2.0 had not yet been compiled, signed, installed on a device or tested against live Firebase. The follow-up work below resolves the build, tests and shared backend, but Apple Developer signing and device testing remain open. See `docs/app-store/README.md` for the verdict and guideline matrix.

## Era 10 — Engineering portfolio merge (Dec 16)

Three repositories are merged into one structured repository with preserved Git history: native `FTCTeamHub` history at root, the prototype and HIG-revamp snapshots under `archive/ftc-2026-2027*`, and the classic app under `archive/app-v1`. This portfolio adds the narrative timeline, detailed changelog, full commit ledger, architecture summary, real-screenshot gallery and static portfolio page.

## Era 11 — Live backend, 2.0 CI build, moderation removal and SwiftData timestamp fix (Dec 17)

- **Live shared backend (`wild-circuits-team-hub`):** registered Firebase iOS app `com.wildcircuits36611.teamhub`, enabled Email/Password and Google providers, set authorized domains, created Firestore Native `(default)` in `nam5`, deployed rules and the `records.data` index override. The live Firestore API rejected the former `messages` composite index as unnecessary, so `indexes` is now empty. A REST smoke test verified unauthenticated denial (403), new verified account + workspace/admin member/membership index creation, chat posting and the ordered chat query; the test data and account were deleted. Rules were redeployed on Dec 17 with coordinator-only deletion for reported chat messages. Any verified account can create its own team workspace in the app without any Firebase setup.
- **CI builds and tests:** run `49982932525` (`74fda06`) went green with 18 unit + 1 native integration + 10 UI tests; run `50231836590` (`d814a6d`) confirms **19 unit + 2 native integration + 10 UI smoke tests** and all four jobs pass. Both unsigned 2.0 (11) IPAs were downloaded and verified with the embedded live plist, Google URL scheme, privacy manifest and export-compliance key.
- **Moderation removal:** team leads can remove a reported chat message from the report review screen after entering a required review note. The message is deleted for the whole workspace, open reports for it are marked reviewed with the lead's identity and time, and Firestore rules allow message deletion only for active coordinators. Covered by emulator rule tests (174/174) and a native integration test.
- **SwiftData timestamp bug:** the stored property `updated` reset to Jan 1, 2001 on fetch (visible in the Robot Issue History screen). Commit `1db9702` renames the stored property to `updatedAt` with `@Attribute(originalName: "updated")` on all nine models, keeps the JSON wire key `updated`, updates five sort queries, and adds a round-trip regression test. Commit `c68c989` removes the computed `updated` aliases, moves every call site to `updatedAt`, and adds a static-audit guard against stored fields named `updated`. Commit `2217e58` fixes deleted or moderated chat messages so they disappear from every open chat and tracks the live Firebase client config and Google callback for zero-setup sign-in; `c137ce1` adds iOS 26 tab bar clearance and `0110573` extends it to Hub. `8ad48c7` adds a Done button to dismiss the Robot Issue keyboard, and `d814a6d` verifies the History row scrolls above the tab bar. CI run `50231836590` confirms all four jobs pass.
- **Layout fix:** Accessibility XXXL sign-in hides the decorative chip row and fits Email, Apple and Google sign-in buttons without hyphenation. The artificial launch overlay was removed. Home, Hub and Robot Issue add bottom clearance for the iOS 26 floating tab bar; Robot Issue adds a keyboard Done button, and the UI test verifies the keyboard dismisses and History sits above the tab bar. The Home capture is at the top of scroll and still shows content behind the glass bar; confirm Home and Hub on device.
- **Honest verdict:** **not yet ready to submit.** Paid Apple Developer membership (Hack Club Cider grant or paid), Sign in with Apple capability and Firebase Apple provider, signed archive, physical-device and live interactive account tests, iPad/submission screenshots and the App Store Connect record remain. See `docs/app-store/README.md`.

## Era 12 — Onboarding edge cases, CI rerun and repository rename (Dec 20)

- **Create and join fixes (`bac18cc`):** team creation checks the 80-character rule limit on Unicode scalars and clarifies offline, permission and other errors. Invite acceptance checks the invite role, keeps an active member's current role, refuses to switch to a different existing team, maps offline/expired/used invite errors, and opens the newly joined team. Invite text says sign-in email instead of Google email.
- **Tests:** 162 edge-case tests in `firebase/edge-cases.test.mjs` plus 14 collaboration tests = **176/176 passing**. New real Auth emulator email/password tests cover create team, invite, join, unverified denial, no role downgrade for an active member, finance denial, and revoke, re-invite and rejoin. A separate verified-email claims test covers mixed-case invites. Unit tests now total 20.
- **CI:** run `50586177643` on commit `bac18cc` passes all four jobs (`firebase`, `ipa`, `film-ipa`, `simulator`) with **20 unit + 2 native integration + 10 UI smoke tests** and 176/176 emulator tests. Both unsigned 2.0 (11) IPAs were downloaded and verified against their `sha256.txt` values, embedded live plist, Google URL scheme, privacy manifest and export-compliance key.
- **Repository rename:** the live repository is now `absingh-code/ftc-APP-Abhi` (old links redirect). Settings links, App Store docs, README, this page, the portfolio and archive notes use the new URL; Privacy Policy, Support and issue URLs returned HTTP 200 on 2026-12-20.
- **Screenshots:** the 17 captures in `docs/screenshots/` remain from run `50231836590`; the only UI text change after that run is the Settings link URL.
- **Verdict:** still **not ready to submit**. Paid Apple Developer membership/signing, the Sign in with Apple capability and Firebase Apple provider, live device/account tests, submission screenshots and App Store Connect remain open.

## Era 13 — Direct onboarding tests, bespoke UI overhaul and full-stack sweep (Dec 21)

- **Direct Swift onboarding tests:** new `Core/Auth/TeamOnboardingBackend.swift` puts a narrow protocol and the live Firestore implementation behind `AuthenticationViewModel.createTeam`, `acceptInvite` and `refreshMemberships`. New `Tests/TeamOnboardingTests.swift` adds **15 tests** (35 unit tests total) that call those methods directly with a fake backend: validation, verified-session checks, admin member write, invite role validation and privilege rejection, active-member role preservation with no write, inactive-member rejoin, invite consumption, joined-team selection, error mapping and invite-link persistence. `refreshMemberships` now waits for an in-flight refresh instead of skipping, closing an onboarding race.
- **Invite links:** `ftcteamhub://join?code=…` and `ftcteamhub://join/<code>` links are parsed, saved as a pending invite across sign-in, sign-up and relaunches, and auto-joined from Team Access. The scheme is registered in `Resources/Info.plist`.
- **Bespoke UI overhaul:** `DS.swift` now defines Editorial Stone & Alabaster (light) and Tactile Obsidian (dark) palettes with 1px hairlines, computed accent tokens (Signal Orange `#F26419`, Cobalt `#2563EB`, Emerald, Obsidian mono), the `HubMark` vector brand mark, segmented pills, copy pill, toast, input fields and restyled buttons. `scripts/make-app-icon.py` renders the same mark into the opaque app icon and launch image. New `AppearanceStudioView` adds surface, accent and 12h/24h clock controls with a live preview. Sign-in, verify-email, Team Access (Join/Create in place), the invite sheet, Home (next-match hero, quick actions, today, operations, collapsed "More") and Hub (masthead card, grouped sections) were rebuilt for one primary action per screen. Settings adds the Appearance entry.
- **Sweep:** no `TODO`/`FIXME` markers remain in shipping sources; no rules, indexes or schema changes, so the emulator suites stay at **176/176**. `static-audit.py` adds checks for the seam, direct tests, URL scheme, brand mark, tokens, studio and icon generator; source manifest regenerated for 81 files. Swift structural check: 68 files, 253 types, 24 models, 51 views.
- **CI and fixes:** the first CI run on `b8b7781` failed to compile (optional workspace in the Hub invite sheet, fixed in `f40fc85`). The run on `f40fc85` exposed a regression from replacing `HubArea` value links with destination links in the Hub list — it caused a SwiftData update loop when pushing Robot Issues or Readiness from Pit — and a mismatched nil-role invite message. Both were fixed in `94138ae`, with a new static-audit guard for the `HubArea` links. CI run `50719521411` on `94138ae` passes all four jobs: 37 unit-bundle tests (20 general + 2 native integration + 15 direct onboarding) and 10 UI smoke tests pass, 176/176 emulator tests pass, and both unsigned 2.0 (11) IPAs are built.
- **Status:** the 17 captures in `docs/screenshots/` were refreshed from run `50719521411` (commit `94138ae`) and now show the redesign for Home (light/dark), sign-in, verify-email, Settings, tasks, scouting, profile, chat, practice, readiness, Robot Issue, sprint and watchlist. Hub, Team Access, the invite sheet and the Appearance studio are not among them yet. IPAs remain unsigned. App Store verdict stays **not ready to submit**.

## Era 14 — Audit hardening and custom Google buttons (Dec 21)

- **Audit pass:** an independent audit graded the Dec 21 work and named concrete gaps. Fixed in `7e19bca`: pending invites survived sign-out and could leak to the next account on the device (now cleared on sign-out, with a Remove invite action in Team Access); segmented pill, copy pill and link rows were 40 points (now 44); Hub showed "Invite a Teammate" twice (now one primary action); the workspace copy pill overrode its dynamic accessibility label; unused accent `@AppStorage` and an unused icon-script constant were removed.
- **Custom Google button:** `1f13ce7` replaces the stock `GoogleSignInButton` rectangles on sign-in and account deletion with a four-color vector `GoogleGlyph` drawn in `Path`, inside `HubSecondaryAction` (52-point headline variant on sign-in, standard hairline button on account deletion), so Google matches the Email and Apple actions in light and dark.
- **Account deletion and shared label:** `24defaa` closes a remaining leak found by a follow-up audit: `deleteAccount` now clears the pending invite, and the Google button label moves into a shared `GoogleButtonLabel` view beside `GoogleGlyph`.
- **CI:** runs `50724122806` on `7e19bca`, `50727267493` on `1f13ce7` and `50730950585` on `24defaa` all pass all four jobs (`firebase`, `ipa`, `film-ipa`, `simulator`): 37 unit-bundle tests (20 general + 2 native integration + 15 direct onboarding) and 10 UI smoke tests pass, 176/176 emulator tests pass, and both unsigned 2.0 (11) IPAs are built as artifacts.
- **Screenshots:** the 17 captures in `docs/screenshots/` were refreshed from run `50730950585` (`24defaa`); sign-in shows the vector Google button. Hub, Team Access, the invite sheet, the Appearance studio, non-default accents, iPad and device views are still not captured.
- **Verdict:** still **not ready to submit** (paid Apple Developer signing, Sign in with Apple capability/provider, device tests, submission screenshots, App Store Connect).

## Era 15 — Simulator captures for Hub, Team Access, invite sheet and Appearance studio (Dec 21)

- **New UI captures (`68dd0f5`):** two UI smoke tests capture six more screens, bringing the suite to 12 UI tests: Hub with the administrator invite action and the invite sheet before and after Create Invitation is tapped (`testHubAndInviteSheet`), and Team Access Join and Create in light mode plus the Appearance studio with the Cobalt accent and 24-hour clock (`testTeamAccessAndAppearanceStudio`). Debug-only fixtures add `--ui-testing-invite` (admin role plus the Hub invite button) and `--ui-testing-membership`; `--ui-testing*` launches reset the stored appearance keys; `InviteView` now takes the team, online state and a send closure instead of the whole workspace; the studio live preview has an accessibility identifier.
- **Google G redraw:** `GoogleGlyph` now uses the official four-color Google G geometry (four filled `Shape` paths in a 48-unit box: red `#EA4335`, blue `#4285F4`, yellow `#FBBC05`, green `#34A853`), replacing the earlier arc-ring drawing; the icon in `GoogleButtonLabel` is 20 points.
- **First CI run (`50740519235`, commit `68dd0f5`):** `firebase`, `ipa` and `film-ipa` pass; the simulator job passes 11 of 12 UI tests and fails `testTeamAccessAndAppearanceStudio`. The failure hierarchy shows both Team Access segment buttons labelled "Team access mode" (one container label hid "Join a Team" and "Create a Team"), and the captures show disabled primary buttons that still look tappable and an invite toast covering the Invitation ready card.
- **Fixes (`5bf4193`):** the container label is removed so each segment keeps its own label; `HubPrimaryAction` and `HubSecondaryAction` read `isEnabled` and switch to a matte raised surface with muted text when disabled; the redundant invite toast and the unused `HubToast` component are removed so the Invitation ready card is the only confirmation. Static audit adds checks for disabled action styling, the single invite confirmation, the new fixtures and the four-color Google G.
- **CI:** run `50837144500` on commit `5bf4193` passes all four jobs (the first two attempts had the `ipa` job cancelled when GitHub could not allocate a macOS runner; the third attempt passed) with 37 unit-bundle tests, 12 UI smoke tests, 176/176 emulator tests and two unsigned 2.0 (11) IPAs; the 23 simulator captures were refreshed from that run. Swift structural check: 68 files, 255 types, 24 models, 51 views.
- **Screenshots:** the 23 captures in `docs/screenshots/` come from run `50837144500` (`5bf4193`). The dark Appearance studio, the Emerald and Obsidian accents, other surface modes, iPad, compact iPhone, VoiceOver and device views are still not captured.
- **Verdict:** still **not ready to submit**.

## Screenshot snapshot at this point

| Era | Upstream repository | Captured screenshots available |
|---|---|---|
| Sep 5–Oct 5 prototype + HIG/desktop branches | `FTC-wildcircuits/FTC-2026-2027` | None committed. Only the app icon and launch storyboard exist. |
| Oct 10 classic app | `absingh-code/app` | None committed. |
| Oct 9–Dec 4 native app through 1.5 (10) | `absingh-code/FTCTeamHub` | CI run `47477616515` built the verified unsigned 1.5 IPAs; its 17 captures were superseded in `docs/screenshots/` by the 2.0 run. |
| Dec 21 Team Hub 2.0 redesign | this repository | **23 real CI simulator captures** (iPhone 17 Pro, iOS 26.2, commit `5bf4193`, run `50837144500`) in `docs/screenshots/`, refreshed from the earlier Console UI set (run `50231836590`, commit `d814a6d`). Includes Hub, the invite sheet, Team Access Join/Create and the Cobalt Appearance studio; no iPad, compact iPhone, VoiceOver, dark studio, Emerald/Obsidian accent or physical-device captures. |

See [screenshots.md](screenshots.md) for all 23 images and their notes.
