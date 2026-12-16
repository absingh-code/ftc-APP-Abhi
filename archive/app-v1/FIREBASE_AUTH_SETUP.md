# Firebase Authentication and Team Sync Setup

## 1. Enable sign-in providers

In Firebase Console, open **Authentication → Sign-in method** and enable **Email/Password** and **Google**. Confirm the Google provider's support email and OAuth settings. The iOS Google client ID and reversed client ID URL scheme are declared in `project.yml`; they must belong to the same Google/Firebase project as `FTCTeamHub/GoogleService-Info.plist`.

## 2. Publish the Firestore rules

Open `firestore-authenticated.rules` in this repository. In Firebase Console, open **Firestore Database → Rules**, replace the existing rules with the contents of that file, and publish them. Do not use open/test-mode rules with real team data.

**Current policy:** any successfully signed-in Firebase user (Email/Password or Google) can read and write team data. No manual `teamMembers` documents are required.

**New collection:** `seasonEvents` — shared practice / league / tournament schedule.

## 3. Approve team members

No per-user approval step is needed. Anyone who can create an account or sign in with Google is automatically allowed by the rules and the app.

## 4. Fresh season / wipe old cloud data

See **`FIREBASE_CLOUD_RESET.md`** for deleting old Firestore collections so the app stays empty after the local store reset.

## 5. Legacy account data

Firebase Authentication validates email/password credentials. Older roster documents may contain a `passwordHash` from the previous design. The roster listener only reads profiles with an empty `passwordHash` field, and a user's next sign-in overwrites that field with an empty value.

## 6. Test the app

1. Run the **Build unsigned iOS IPA** workflow.  
2. Sideload the build.  
3. Sign in with email/password or Google.  
4. Confirm season schedule on the Dashboard and the floating **FTC AI** button.  
5. Test sync on a second device.

## 7. Gemini API key

The Gemini API key is stored in the device Keychain (user-entered). For production distribution, prefer a backend proxy so the key is not on-device.
