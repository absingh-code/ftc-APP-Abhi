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

1. Follow [Firebase Authentication and Team Sync Setup](FIREBASE_AUTH_SETUP.md).
2. Confirm `FTCTeamHub/GoogleService-Info.plist` belongs to your Firebase project and the OAuth client IDs in `project.yml` match it.
3. Enable Email/Password and Google providers in Firebase Authentication.
4. Publish the rules in `firestore-authenticated.rules` and approve users through `teamMembers/{firebaseUID}` documents.
5. Run `xcodegen` (or open in Xcode), then build.

Do not embed API keys in source. The Gemini screen lets you enter a key, which is stored in the device Keychain; for production, use a backend proxy.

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
