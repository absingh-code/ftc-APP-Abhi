# Firebase Authentication and Team Sync Setup

## 1. Enable sign-in providers

In Firebase Console, open **Authentication → Sign-in method** and enable **Email/Password** and **Google**. Confirm the Google provider's support email and OAuth settings. The iOS Google client ID and reversed client ID URL scheme are declared in `project.yml`; they must belong to the same Google/Firebase project as `FTCTeamHub/GoogleService-Info.plist`.

## 2. Publish the Firestore rules

Open `firestore-authenticated.rules` in this repository. In Firebase Console, open **Firestore Database → Rules**, replace the existing rules with the contents of that file, and publish them. Do not use open/test-mode rules with real team data.

**Current policy:** any successfully signed-in Firebase user (Email/Password or Google) can read and write team data. No manual `teamMembers` documents are required.

## 3. Approve team members

No per-user approval step is needed. Anyone who can create an account or sign in with Google is automatically allowed by the rules and the app.

If you later want to restrict access again, restore the previous `activeTeamMember()` checks in `firestore-authenticated.rules` and the membership gate in `AuthenticationManager.swift`.

## 4. Legacy account data

Firebase Authentication now validates email/password credentials; the app no longer compares locally stored hashes for login. Older roster documents may contain a `passwordHash` from the previous design. The roster listener only reads profiles with an empty `passwordHash` field, and a user's next sign-in overwrites that field with an empty value. Profiles are migrated as users sign in. Do not use the old local-password system.

## 5. Test the app

1. Run the **Build unsigned iOS IPA** workflow.
2. Install the build using your existing sideloading method.
3. Sign in with email/password or Google — access should work immediately with no UID approval step.
4. Test sign-out, app relaunch, and sync on a second device.

A successful unsigned build does not prove OAuth or Firestore rules work at runtime; test on a real device.

## 6. Gemini API key

The Gemini API key is no longer embedded in the source in this branch. The app stores a user-entered key in the device Keychain, but client-side keys can still be extracted. For production distribution, use a backend service to keep the Gemini key private.

If a key was committed while the repository was public, rotate/revoke it in Google AI Studio even after changing repository visibility or removing it from the latest source.
