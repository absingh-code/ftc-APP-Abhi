# Design System

Team Hub 2.0 uses a small, bespoke SwiftUI design system. The December 21 overhaul replaced the earlier blue-accent Console look with two flagship surface modes, curated accent colors, a custom vector brand mark and a focus-first layout. The December 23 "Obsidian & Titanium" pass (commit `07595fb`) adds the full-bleed obsidian launch splash with a code-drawn frosted-glass orb, a slimmer minimal `HubMark`, cooler alabaster/obsidian tokens, monochrome Obsidian as the default accent, and smoother root, press and segmented-control motion. Tokens live in `Core/DesignSystem/DS.swift`; screen code consumes them instead of scattering color and radius literals.

> **Evidence note:** The 24 simulator captures in `docs/screenshots/` were refreshed from CI run `51236013009` (commit `07595fb`) and show the December 23 design system on iPhone 17 Pro (iOS 26.2), including the new `Launch-splash-dark` capture: the obsidian launch field and the frosted orb with no text. The other 23 captures show Home light/dark, sign-in (light, with the shorter hero line and four-color vector Google button; Accessibility XXXL dark), verify-email, Settings, tasks, scouting, profile, chat, practice, readiness, Robot Issue, sprint, watchlist, Hub with the administrator invite action, the invite sheet before and after Create Invitation is tapped, Team Access Join and Create in light mode, and the Appearance studio with the Cobalt accent and the Clock control and selected 24-hour pill above the floating tab bar. The dark Appearance studio, other surface modes, Signal/Emerald accents, Operations, iPad and device views still need a visual pass. Regenerate captures with `bash scripts/test-ios.sh` on a Mac.

## 1. Surface modes

Colors are adaptive `UIColor` values resolved per appearance, so SwiftUI previews and screenshots match the running app.

### Light — "Alabaster & Titanium"

| Token | Value | Use |
|---|---|---|
| `background` / `canvas` | `#F5F5F7` | Cool alabaster canvas |
| `surface` | `#FFFFFF` | Crisp white modular cards, sheets, grouped rows |
| `raised` | `#ECECF0` | Nested tiles, icon wells, segmented track |
| `hairline` / `stroke` | `#E3E3E8` | 1px structural borders and dividers |
| `ink` | `#0B0B0F` | Obsidian ink for titles, figures and icons |
| `muted` / `detail` | `#6E6E78` | Muted slate labels and metadata |

### Dark — "Obsidian & Titanium"

| Token | Value | Use |
|---|---|---|
| `background` / `canvas` | `#07070A` | Deep obsidian field; also the launch screen color |
| `surface` | `#111114` | Raised graphite cards |
| `raised` | `#1A1A1F` | Nested tiles, icon wells, segmented track |
| `hairline` / `stroke` | `#24242B` | 1px structural borders |
| `ink` | `#F5F5F7` | Chalk ink |
| `muted` / `detail` | `#9A9AA4` | Secondary labels |

Semantic tones: `ready` / `mint` (`#047857` light, `#34D399` dark), `signal` (`#C2410C` light, `#FB923C` dark for urgency), `allianceRed` (`#B91C1C` / `#FF6B63`), `allianceBlue` (`#1D4ED8` / `#7CB4FF`). Cards stay flat with 1px hairlines; gradients, blur and glow are used only by the launch splash (`App/WildCircuitsLaunchView.swift`).

## 2. Accent colors

`AccentChoice` in `DS.swift` defines four intentional accents. `DS.Color.action`, `DS.Color.onAction` and `DS.Color.accent` are computed from the stored `accentChoice` value, so changing the accent in the studio re-themes primary buttons, links, focus rings and selection on the next render. **Obsidian (monochrome) is the default** when no choice is stored, keeping the workspace calm and letting semantic status colors carry meaning. `Resources/Assets.xcassets/AccentColor.colorset` matches the Obsidian ink tones.

| Choice | Button fill (light / dark) | Text on fill (light / dark) | Tint (light / dark) |
|---|---|---|---|
| Obsidian (default) | `#0B0B0F` / `#F5F5F7` | `#FFFFFF` / `#0B0B0F` | `#0B0B0F` / `#F5F5F7` |
| Signal | `#F26419` / `#F26419` | `#0B0B0F` / `#0B0B0F` | `#C2410C` / `#FB7C3C` |
| Cobalt | `#2563EB` / `#2563EB` | `#FFFFFF` / `#FFFFFF` | `#1D4ED8` / `#60A5FA` |
| Emerald | `#047857` / `#34D399` | `#FFFFFF` / `#0B0B0F` | `#047857` / `#34D399` |

## 3. Brand mark

`HubMark: Shape` is the bespoke vector mark, drawn in a 64-unit box from three slim polygons:

- a left monolith from `(14, 15)` to `(20, 9)`–`(20, 55)`–`(14, 55)` with a chamfered top-left corner,
- a right monolith from `(44, 9)`–`(50, 9)`–`(50, 49)`–`(44, 55)` with a chamfered bottom-right corner,
- a rising diagonal bridge `(20, 38)`–`(44, 23)`–`(44, 29)`–`(20, 44)`.

It reads as an architectural "H" for Hub and as a step upward for progress. The slimmer pillars and wide negative space keep it light from a 20-point masthead mark to a 28-point identity tile. It renders in `DS.Color.ink` (monochrome, currentColor-style). `TeamIdentity` uses the mark for the app identity and team 36611, and a geometric monogram tile for other teams.

The same geometry generates the app icon: `scripts/make-app-icon.py` rasterizes it into an opaque 1024×1024 RGB PNG (no alpha or `tRNS` chunk) with the mark at 46% of the icon edge in alabaster `#F3F3F6` over an obsidian field with a top-centered titanium sheen (`#14151B` center to `#060609` edges). No third-party imaging library is required. The portfolio page (`index.html`) uses the inline SVG mark as its favicon and header brand.

## 4. Launch screen and splash

- **Native launch screen:** `Resources/Info.plist` sets `UILaunchScreen` to `UIColorName = LaunchBackground` only. `LaunchBackground.colorset` is deep obsidian `#07070A` in light and dark appearance. There is no `UIImageName` and no full-size launch image, so the logo can no longer stretch across the screen. The old 1024×1024 `TeamHubMark.imageset` was removed.
- **Splash (`App/WildCircuitsLaunchView.swift`):** a full-bleed obsidian field, a whisper-soft radial titanium sheen that reaches clear before the edges (no vignette or seam), and `FrostedOrbView(diameter: 84)` in the exact center with no text. The orb is drawn in code: a cool frosted-glass body (radial gradient plus a top-leading clear highlight and bottom-trailing shade), a soft top-left ellipse highlight, a tiny core glint, a faint lower-right bounce light, a directional rim stroke and a soft halo.
- **Handoff (`App/ContentView.swift`):** on a normal cold launch the orb settles from 0.92 scale and zero opacity over 0.65 seconds (`easeOut`); Reduce Motion shows it at rest immediately. The splash stays until the session check finishes and for at least 1.2 seconds from view creation, then crossfades into the first app screen over 0.6 seconds (`easeInOut`). There is no looping animation and no text. `--ui-testing*` launches skip the splash and the root crossfade; `--ui-testing-splash` holds the splash still for eight seconds so `testLaunchSplash` can capture `Launch-splash-dark`.

## 5. Typography

| Token | Style |
|---|---|
| `display` | `.largeTitle.bold()` |
| `title` | `.title2.semibold()` |
| `headline` | `.headline` |
| `body` | `.body` |
| `label` | `.subheadline.medium()` |
| `caption` | `.footnote` |
| `number` | `.title3.semibold().monospacedDigit()` |

Display headlines on rebuilt screens use tight tracking (`-1.2` to `-2.0`). Editorial figures use `.fontWidth(.compressed)` with `.monospacedDigit()` so timers, scores and counters do not jitter. No custom font is bundled; Dynamic Type text styles are used throughout.

## 6. Spacing, shape and depth

- Spacing scale: 4, 8, 12, 16, 20, 24, 32 (`xs`–`xxxl`).
- Screen inset: 20 points (`xl`); rebuilt onboarding, home and studio screens cap content at 520–640 points and center it on iPad.
- Card padding: 20 points; card radius: 22 (`row`); control radius: 14 (`control`); fields and primary buttons are 52 points tall; minimum tap target 44 points. Home quick-action tiles use the same 22-point radius.
- Structure comes from 1px hairlines (`DS.Color.hairline`) and flat layered surfaces. No drop shadows.
- Native inputs are replaced on rebuilt screens by `HubInputField`: a hairline container with an accent focus ring and red error ring. Native system controls keep their accessibility behavior elsewhere.

## 7. Components

| Component | Behavior |
|---|---|
| `HubSurface` | Card with 20-point padding, 22-point radius and 1px hairline border. |
| `HubPrimaryAction` | Full-width 52-point accent-filled button; uses `onAction` contrast text; press scale 0.975 and opacity feedback over 0.18 seconds; respects Reduce Motion. When disabled it drops the accent fill for the matte `raised` surface with muted ink and a hairline border, so it never looks tappable. |
| `HubSecondaryAction` | Outlined surface button for a secondary action; 44 points by default, with optional height and font for the 52-point editorial sign-in and verify actions. Disabled actions use muted ink. |
| `HubPressStyle` | Tactile press feedback for custom tappable cards and tiles (scale 0.975, opacity 0.9, 0.18 seconds `easeOut`). |
| `HubSegmentedPill` | Hardware-inspired segmented control with a sliding selected segment (`.snappy(duration: 0.26)`), hairline track and text-weight selection. Used for Join/Create, surface mode, invite role and 12h/24h clock. |
| `HubCopyPill` | 44-point one-tap copy pill that morphs to "Copied ✓" for two seconds with success haptics; its accessibility label follows the state. |
| `HubInputField` | Hairline text-field container with focus ring, error ring and 52-point height; focus and error rings animate over 0.2 seconds. |
| `HubMarkView` / `HubMark` | Adaptive monochrome vector brand mark with slim geometry. |
| `FrostedOrbView` | Code-drawn frosted-glass orb with halo, specular highlight and rim light; used only by the launch splash. |
| `GoogleGlyph` | Four-color vector Google "G" drawn in `Path`; used inside the design-system Google sign-in buttons so Google matches the Email and Apple actions in both appearances. |
| `TeamIdentity` | 48-point mark or monogram tile, team name and `FTC #number`; combined accessibility element. |
| `StatusLabel`, `ConsoleEyebrow`, `ConsoleRule`, `ConsoleMetric`, `ConsoleStatus`, `MatchClock`, `OperationsBar` | Editorial status and figure components used by Home, Hub and Operations. `MatchClock` honors the 12h/24h clock preference. |
| `DataNotice`, `FormSaveError` | Unavailable/stale data with optional retry; inline error with the `updatesFrequently` trait. |

## 8. Personalization studio

`Features/Team/AppearanceStudioView.swift` is opened from Settings → Appearance. It contains:

- a live preview card rendered with the selected surface mode, accent and clock format;
- a segmented **Surface** control (System / Light / Dark) with one-line detail text ("Alabaster canvas, white cards and obsidian ink.", "Obsidian canvas, graphite cards and chalk ink.", "Follows the device appearance.");
- four accent swatches (Signal, Cobalt, Emerald, Obsidian) with selection ring and one-line detail (for Cobalt: "Cobalt #2563EB. Themes buttons, links and selected states. Button text keeps contrast.");
- a segmented **Clock** control (12-hour / 24-hour) used by `MatchClock`, with the detail "Used by the next-match clock and match day brief."

The default stored accent is Obsidian (`.mono`); `AccentChoice.selected`, the studio and Settings' current-style summary all fall back to it. The preview card uses the new token values for its mock canvas. The scroll view has bottom tab-bar clearance (`.floatingTabBarClearance()`), so the Clock control can scroll above the floating tab bar. Preferences persist in `UserDefaults` through `@AppStorage` (`appearance`, `accentChoice`, `clock24Hour`, plus the existing `localAssistantEnabled`) and apply immediately, with no animation. They are device-local and intentionally not written to Firestore: the deployed rules have no user profile document, and adding one would need a rules change and deployment. This is recorded in `docs/known-limitations.md`.

## 9. Screen focus

- **Launch** — full-bleed obsidian, a small centered frosted orb, no text; settles, holds briefly, then crossfades into the first screen.
- **Sign-in** — brand mark, tight "Team Hub" hero, one primary action (Continue with Email), Apple and Google below a hairline "OR" divider, and one short privacy line.
- **Verify email** — title, one instruction card, one primary check button, resend below; other account actions sit in a quiet grouped card.
- **Team Access** — "Join a Team / Create a Team" segmented pill switches the form in place. Join shows one code field with inline validation and one primary Accept button; Create shows name, number and code fields with inline validation, a generated code with copy/new pills, and one primary Create button. Existing teams appear first for quick reopening; account actions sit at the bottom and the toolbar. No sheet, no page reload.
- **Invite sheet** — email and role pill, one primary create button that stays disabled until the email is valid, then an invitation-ready card with the workspace code, copy pill, share text containing an `ftcteamhub://join?code=…` link, and Done. The card is the only confirmation; no toast overlaps it.
- **Home** — next-match hero with one primary "Open Match" action, three quick action tiles, today's critical issues and due tasks, Operations summary, then a collapsed "More for today" disclosure for competitions, calendar, inventory alerts, tools and team readiness. While the schedule loads the hero shows a redacted placeholder skeleton; a failed load with no cached match shows a "Schedule unavailable" notice with Retry; pull-to-refresh re-fetches events and detail through `CompetitionWorkspace.refreshAll()`.
- **Hub** — team masthead card with the mark, compressed team name, role and sync pills, workspace code with a copy pill and a FIRST profile link; one primary "Invite a Teammate" button for coordinators; grouped hairline sections for Operations, Competition & build, Team tools, Communication, Membership and Account.
- **Settings** — Appearance studio entry, current style summary, Local Assistant toggle, account rows, app links and destructive actions.

## 10. Motion

- Standard navigation and sheet transitions are system-provided.
- **Root screens:** `ContentView` crossfades between auth stages (sign-in, verify email, Team Access, workspace) over 0.28 seconds `easeInOut`, keyed on a stable stage string; forms and sheets that stay on the same screen are unaffected. UI-test launches disable this animation.
- **Launch:** the splash orb settles over 0.65 seconds; the splash crossfades out over 0.6 seconds after at least 1.2 seconds. No looping animation, parallax, autoplay or longer artificial delay.
- Segmented pills slide with `.snappy(duration: 0.26)`; copy confirmation and invite-success reveal use `easeOut(duration: 0.2)`; pressed controls scale to 0.975 over 0.18 seconds. Appearance studio changes apply without animation.
- Reduce Motion disables press scaling, the sliding pill animation, the orb settle and the root crossfade; the orb is shown at rest and the splash uses a 0.05-second fade.

## 11. Accessibility and verification

- Tap targets meet 44 points; primary controls are 52 points.
- Focused inputs use a 1.5px accent ring plus the system caret; errors use a red ring plus inline text, so color is never the only signal.
- Copy confirmation includes text ("Copied ✓"), haptics and an updated accessibility label.
- Combined rows keep labels where separate elements would be noise; decorative icons are hidden. The splash is decorative and hidden from accessibility.
- Errors announce as frequently updating content.
- The 14 UI tests cover the launch splash capture (fixture), the Sign-in hero, email sheet, Accessibility XXXL sign-in, verify-email error state, Settings → Appearance row, Home "Open Match", "Report a Robot Issue", Hub → Work/Practice Lab/Pit → Robot Issues/readiness, tab bar clearance, Hub and the invite sheet (fixture administrator), Team Access (`testTeamAccessJoinAndCreate`) and the Appearance studio (`testAppearanceStudio`: Cobalt accent and 24-hour clock selected, then the studio scrolls until the Clock control sits above the floating tab bar). Operations, coordinator finance and the invite-link flow remain outside the UI suite. Home pull-to-refresh (`CompetitionWorkspace.refreshAll()`) is covered by the static audit, not by a UI swipe.
- Verified visually in simulator captures: the obsidian launch splash with the frosted orb (dark), Home (light/dark), sign-in (light and Accessibility XXXL, with the shorter hero and the four-color vector Google button), verify-email, Settings, tasks, scouting, profile, chat, practice, readiness, Robot Issue, engineering sprint, watchlist, Hub (administrator fixture), the invite sheet before and after Create Invitation is tapped, Team Access Join and Create in light mode, and the Appearance studio with the Cobalt accent, the Clock control and selected 24-hour pill above the floating tab bar. The UI suite taps the Create a Team segment, checks it is selected, and checks the Cobalt swatch and 24-hour clock are selected. Not yet verified visually: the dark studio, System surface mode, Signal and Emerald accents, Operations, account deletion, live sign-in, and any device, iPad, compact, landscape, VoiceOver or Reduce Motion view.
