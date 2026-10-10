# FTC Team Hub — Complete Native Build

Full-feature FIRST Tech Challenge team management app.

## Included features

| Module | Status |
|--------|--------|
| Google Sign-In | Yes |
| Firebase sync (roster, tasks, notebook, ideas, inventory, scouting, chat, settings) | Yes |
| Engineering Notebook (search, tags, templates, author stamp, Firestore sync) | Yes |
| Tasks / Kanban | Yes |
| Ideas + upvotes | Yes |
| Scouting (local + sync, CSV) | Yes |
| Pit Ops / Inventory + QR | Yes |
| Chat (Firestore) | Yes |
| Roster / Team members | Yes |
| Match timer, scoring simulator, testing logs | Yes |
| FTCScout live data client | Yes |
| Rulebook Q&A (Gemini) | Yes — new |
| Calendar / events | Yes |
| Dark native UI | Yes |

## Setup

1. `xcodegen` (or open in Xcode)
2. Replace `YOUR_GOOGLE_CLIENT_ID` in project.yml / Info.plist
3. Keep or replace `GoogleService-Info.plist` with your Firebase project
4. Set Gemini API key at runtime via `GeminiService.shared.apiKey = "..."` (store in Keychain)
5. Build

## Gemini Rulebook

Open **Rulebook Q&A** from Team or Work hub. Requires a Gemini API key from Google AI Studio.

## Unsigned IPA

Use the included `.github/workflows/build-unsigned-ipa.yml` or local:

```bash
xcodegen
xcodebuild archive -scheme FTCTeamHub -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath build/FTCTeamHub.xcarchive \
  CODE_SIGNING_ALLOWED=NO
```

Then package the `.app` into an IPA and sideload.
