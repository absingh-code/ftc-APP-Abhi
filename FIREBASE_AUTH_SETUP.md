# Firebase Authentication and Team Sync Setup

## 1. Enable sign-in providers

In Firebase Console, open **Authentication → Sign-in method** and enable **Email/Password** and **Google**. Confirm the Google provider's support email and OAuth settings. The iOS Google client ID and reversed client ID URL scheme are declared in `project.yml`; they must belong to the same Google/Firebase project as `FTCTeamHub/GoogleService-Info.plist`.

## 2. Publish the Firestore rules

Open `firestore-authenticated.rules` in this repository. In Firebase Console, open **Firestore Database → Rules**, replace the existing rules with the contents of that file, and publish them. Do not use open/test-mode rules with real team data.

The rules deny shared-data access unless the signed-in Firebase UID has an active membership document. Client-side users cannot create or activate membership records.

## 3. Approve a team member

1. Let the team member create an email/password or Google account in the app.
2. If the account is not approved, the app displays the Firebase UID and a **Copy UID** action.
3. In Firebase Console, open **Firestore Database → Data** and create a collection named `teamMembers` if needed.
4. Create a document whose document ID is exactly that Firebase UID.
5. Add `active` as a **boolean** field with value `true`.

Only a trusted administrator should create or edit these documents. To revoke access, set `active` to `false` or delete the membership document.

## 4. Legacy account data

Firebase Authentication now validates email/password credentials; the app no longer compares locally stored hashes for login. Older roster documents may contain a `passwordHash` from the previous design. The new roster listener only reads profiles with an empty `passwordHash` field, and an approved user's next sign-in overwrites that field with an empty value. Profiles are migrated as users sign in. Do not use the old local-password system.

## 5. Test the app

1. Run the **Build unsigned iOS IPA** workflow.
2. Install the build using your existing sideloading method.
3. Verify an unapproved account is blocked and displays its UID.
4. Approve that UID using the steps above, then sign in again.
5. Test email/password, Google sign-in, sign-out, app relaunch, and sync on a second approved device.

A successful unsigned build does not prove OAuth or Firestore rules work at runtime; test on a real device.

## 6. Gemini API key

The Gemini API key is no longer embedded in the source in this branch. The app stores a user-entered key in the device Keychain, but client-side keys can still be extracted. For production distribution, use a backend service to keep the Gemini key private.

If a key was committed while the repository was public, rotate/revoke it in Google AI Studio even after changing repository visibility or removing it from the latest source.
