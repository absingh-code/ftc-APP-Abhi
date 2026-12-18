# Design System

The app uses a small, native system: system type, system materials where appropriate, one blue action accent, and restrained neutral surfaces. Version 2.0 adds an editorial **Console** layer for Home, Hub and Operations: compressed display numerals, hairline rules, a warm signal accent for match-critical items, and a mint tone for confirmed readiness and money. Tokens live in `Core/DesignSystem/DS.swift` and `Core/DesignSystem/Console.swift`; screen code consumes them rather than scattering literals.

## 1. Color

Colors are adaptive `UIColor` values resolved per appearance, so SwiftUI previews and screenshots match the running app.

| Token | Light | Dark | Use |
|---|---|---|---|
| `background` | `#F5F6F8` | `#000000` | Screen background |
| `surface` | `#FFFFFF` | `#1C1C1E` | Cards, grouped rows, sheets |
| `raised` | `#E9EBEF` | `#2C2C2E` | Nested tiles, icon wells, secondary buttons |
| `stroke` | `#DCE0E5` | `#202022` | Card outline at 65% opacity |
| `detail` | `#515862` | `#8E8E93` | Supporting metadata |
| `action` | `#1C58AF` | `#0A84FF` | Primary filled button |
| `onAction` | `#FFFFFF` | `#000000` | Text/icon on `action` |
| `ready` | `#248A3D` | `#30D158` | Ready, success, in-stock |
| `canvas` | `#F4F3EE` | `#0B0D10` | Editorial screens and grouped scroll backgrounds |
| `ink` | `#17181A` | `#F3F4F5` | Primary editorial text and figures |
| `muted` | `#6C6E70` | `#A4A9AF` | Editorial metadata |
| `hairline` | `#DCDAD2` | `#2A2E34` | Section rules and dividers |
| `signal` | `#A65312` | `#FFB067` | Next match, pending approval, live urgency |
| `mint` | `#0E7C66` | `#63E0BC` | Confirmed, remaining, healthy totals |
| `allianceRed` / `allianceBlue` | accessible red / blue | accessible red / blue | Alliance labels only |
| `accent` (asset) | `#007AFF` | `#0A84FF` | Links, selection, interactive tint |
| `labelPrimary` | system primary | system primary | Titles and body |
| `labelSecondary` | system secondary | system secondary | Metadata and captions |

Launch background (`LaunchBackground` asset): light `#F5F8FB`, dark `#0C131C`. The static launch screen and the in-app launch view use it so the handoff does not flash.

Semantic colors are intentionally limited. Status uses `ready` plus system `.orange`/`.red` only where the state demands it (critical issue, failure). No decorative gradients, no tinted glass, no category rainbow.

## 2. Type

| Token | Style |
|---|---|
| `display` | `.largeTitle.bold()` |
| `title` | `.title2.semibold()` |
| `headline` | `.headline` |
| `body` | `.body` |
| `label` | `.subheadline.medium()` |
| `caption` | `.footnote` |
| `number` | `.title3.semibold().monospacedDigit()` |

All styles are Dynamic Type text styles, so they scale with the user's setting. Numeric match, rank, and score values use `monospacedDigit` to prevent layout jitter. No custom font is bundled; the app inherits San Francisco and the user's preferred size.

## 3. Spacing and shape

- Spacing scale: 4, 8, 12, 16, 20, 24, 32 (`xs`–`xxxl`).
- Screen content inset: 20 points (`xl`).
- Card padding: 16 points (`lg`).
- Card radius: 14 (`row`); control radius: 12 (`control`).
- Minimum control: 44 points; team mark: 48 points.
- Cards use a 0.5-point stroke at 65% opacity instead of a heavy border or shadow.

The layout is a single column on iPhone. Dense data is grouped into cards rather than compressed into a grid. Rows use the full width and align trailing values with tabular digits.

## 4. Components

| Component | Behavior |
|---|---|
| `HubSurface` | Surface/raised card with padding, radius, and hairline stroke. |
| `HubPrimaryAction` | Full-width 44-point filled button; darkens on press; respects Reduce Motion. |
| `TeamIdentity` | 48-point team mark, team name, `FTC #36611`; combined accessibility element. |
| `StatusLabel` | Capsule label with icon and tinted 12% background. |
| `DataNotice` | Title, explanation, optional retry; used for unavailable/stale data. |
| `FormSaveError` | Inline error with `updatesFrequently` accessibility trait. |

Screens also use native `Form`, `List`, `Section`, `NavigationStack`, `TabView`, `.searchable`, `.refreshable`, `ShareLink`, `PhotosPicker`, and `fileImporter`. Native controls are preferred over custom recreations because they inherit accessibility, keyboard, and appearance behavior.

## 5. Layout patterns

- **Wide hero:** next match, event, or team identity with one primary action. Used on Home, event detail, team profile.
- **Stat strip:** two or three equal tiles with a number, label, and optional note. Used for readiness, record, rank, inventory.
- **Grouped list:** sectioned rows with a leading icon well and trailing value/chevron. Used in Hub tools and settings.
- **Form:** grouped input sections with a persistent save action and inline validation. Used for scouting, issues, tasks, invitations.
- **Empty state:** icon, one sentence, one action. Never a blank screen.
- **Data notice:** stale/fallback/unavailable state with source and retry.

## 6. Motion

- Standard navigation and sheet transitions are system-provided.
- Press feedback uses a subtle scale (0.97) and spring only when Reduce Motion is off.
- Launch uses the system launch screen only (app mark on `LaunchBackground`); no artificial timed overlay.
- No looping animation, parallax, or autoplaying video.
- Film playback is user-initiated.

## 7. Accessibility

- Interactive rows and buttons meet the 44-point minimum.
- Team identity, status, and composite rows combine labels where separate elements would be noise.
- Icons that duplicate text are hidden from accessibility.
- Errors announce as frequently updating content.
- Dynamic Type is used throughout; one CI capture runs at an accessibility text size.
- Color is not the only signal: status labels include text and an icon.
- Reduce Motion is checked for the launch overlay and button press.
- Reduce Transparency is inherited from system materials; the app does not add custom blur.

Not yet verified: VoiceOver rotor order on every screen, Switch Control, Bold Text, Increase Contrast, and landscape/iPad layouts.

## 8. Content and tone

- Labels are short and literal: "Next match", "Saved teams", "Ready to verify".
- Numbers are never rounded to imply precision that the provider did not supply.
- A missing value shows "—" or an explanatory line, never `0`.
- Provider data is labeled "FTCScout" and carries a retrieval time.
- The assistant is labeled "On-device" and never implies cloud processing.
- Errors say what happened and what to do next; they do not blame the user.

## 9. Reference mapping

The brief named Reminders for grouped work lists, Messages for the bottom composer and inline retry, Apple Sports for the compact-score-to-detail transition, and Apple's data-entry guidance for grouped scouting controls and review before submission. Those patterns are visible in the task filters, chat composer, match rows/detail, and scouting review step.

Three of the four December 5 references were visible in this work session: the editorial split clock with the warm orange field, the analytics/onboarding composition with deliberate chart hierarchy, and the monochrome minimal screens with fine separators. The calm smart-home reference was not available, so only its described principles (compact operational controls, purposeful chart surfaces) were applied. Nothing from the images is traced, embedded or redistributed. The editorial clock informs the Home match block and Operations figures; the monochrome compositions inform the hairline rules and restrained canvas; the analytics composition informs the category bars and ledger hierarchy, not its purple theme.

Exact pixel comparison of the original two screenshots is still not possible: they are not present in either repository or this workspace. The CI captures in `docs/screenshots/` are the visual evidence for the 2.0 build. Operations, Create Team and Join with code screens still have no captures, so their layout is source-reviewed rather than visually verified.

## 10. Editorial Console layer (2.0)

`Console.swift` adds the following. All values shown are real records; no metric is invented for the composition.

| Component | Purpose |
|---|---|
| `ConsolePageHeader` | Eyebrow, compressed display title, optional detail and a trailing status. |
| `ConsoleEyebrow` | Short tracked caption; used once per block, not on every row. |
| `ConsoleRule` | A single hairline between operational groups instead of another card. |
| `ConsoleMetric` | Label, tabular figure, optional detail and tone. |
| `ConsoleStatus` | Text status with a thin outline, readable without color. |
| `MatchClock` | Large compressed start time, zone abbreviation, and “Time pending” when the feed has no time. |
| `OperationsBar` | Thin plan/commitment bar; clamped and hidden from accessibility because the number is also stated in text. |

Typography: the display face is still San Francisco. Editorial figures use `.system(.largeTitle, ...).weight(.bold).fontWidth(.compressed)` with `.monospacedDigit()` and `minimumScaleFactor`, so they scale with Dynamic Type rather than using a fixed point size. No novelty font is bundled.

Screen use:

- **Home** — next match becomes match identity plus a large start time, followed by a two-column quick-action grid and an Operations strip (remaining plan, approvals, next meeting).
- **Hub** — team number, compressed team name, role/sync status and a grouped directory; Operations gets its own section instead of a wall of equal tiles.
- **Operations** — remaining-plan hero, approval queue, directory rows, then Finance, Procurement, Part plan and Meetings detail screens built from rules and figures, not cards on cards.

Accessibility: every row keeps a 44-point target, the compressed numerals remain text, status has words as well as tone, and the plan bar is not the only carrier of a value. Accessibility XXXL sign-in is fixed and captured in `sign-in-accessibility-dark.png`; VoiceOver and largest text on other screens still need a device/simulator pass.

## 11. Known visual issues

1. The iOS 26 floating tab bar clearance is added to Home, Hub and Robot Issue with bottom safe-area insets; Robot Issue also has a keyboard Done button. The UI test checks the keyboard dismisses and History sits above the tab bar. Home and Hub captures are at the top of scroll, so they still show content behind the glass bar; confirm them on device.
2. Launch overlay: the artificial 1.85-second overlay and sleep were removed in the 2.0 build.
3. Only iPhone 17 Pro captures exist; compact iPhone, iPad, and landscape layouts are unverified.
4. 2.0 CI captures exist for Home, Hub, Work, readiness, sprint, chat, settings and sign-in states; Operations, Create Team, Join with code, account deletion, iPad and VoiceOver screens are not captured yet.
5. The Home Operations panel adds a fourth quick surface below the shortcuts; at accessibility text sizes the order should be rechecked on device.

These are tracked in `docs/known-limitations.md`.
