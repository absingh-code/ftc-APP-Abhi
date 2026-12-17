# Account Lifecycle: Apple Sign-In, Reauthentication, and Deletion

> **Status: source implementation only.** The delivered `1.5 (10)` IPAs come from commit `bc05ca7` and do **not** contain these changes. Both features need a new archive with the Sign in with Apple capability, a new Firebase provider configuration, and live-account testing. They cannot be treated as shipped or verified until that build exists.

## What changed

| File | Purpose |
|---|---|
| `Core/Auth/AppleSignIn.swift` | Raw/hashed nonce generation, Apple error mapping, reauthentication methods, deletion plan and workspace-ownership types, device-local cleanup with a retry journal. |
| `Core/Auth/AuthenticationViewModel.swift` | Apple credential and authorization-code exchange, display-name capture, provider-aware reauthentication, Apple token revocation, server-read deletion preflight, administrator handoff, invitation cancellation, Firebase account deletion, local-cleanup retry. |
| `Core/Auth/DeleteAccountView.swift` | Deletion review, successor picker, pending-invitation warning, reauthentication, typed confirmation, and final destructive action. |
| `Core/Auth/AuthenticationView.swift` | Official Sign in with Apple button; deletion entry points on Team Access and email-verification screens. |
| `Features/Team/TeamTabView.swift` | Delete Account entry in Settings. |
| `scripts/Device.entitlements` | `com.apple.developer.applesignin` for device builds. |
| `scripts/Simulator.entitlements` | The same entitlement for simulator and UI-test builds. |
| `firebase/firestore.rules` | Apple provider acceptance, administrator promotion, role-normalized self-departure, membership-index deletion, administrator invite listing, coordinator invite cancellation, personal watchlist cleanup. |
| `firebase/workspace.test.mjs` | Emulator coverage for Apple claims, handoff, invite listing and cancellation, role-normalized departure, and account-scoped cleanup. |

## Sign in with Apple

### Build and provider configuration

1. In the Apple Developer portal, enable **Sign in with Apple** for App ID `com.wildcircuits36611.teamhub`.
2. Regenerate the development, Ad Hoc, or distribution provisioning profile after enabling the capability. The profile must include the entitlement or installation/signing will fail.
3. `project.yml` applies `scripts/Device.entitlements` to device builds and `scripts/Simulator.entitlements` to simulator builds. The entitlement is `com.apple.developer.applesignin = ["Default"]`.
4. In Firebase Authentication, enable the **Apple** provider. Firebase requires a Service ID, Apple Team ID, Key ID, and the `.p8` private key. Complete the Services ID and OAuth code-flow configuration as well; `Auth.revokeToken(withAuthorizationCode:)` uses it during deletion. The `.p8` belongs in the Firebase console or an approved secret store, never in this repository, an IPA, a build log, or chat.
5. Deploy the updated rules before testing sign-in:
   ```bash
   firebase deploy --only firestore:rules
   ```
6. Confirm the built app's entitlements after signing:
   ```bash
   codesign -d --entitlements :- /path/to/FTCTeamHub.app
   ```
   The output must contain `com.apple.developer.applesignin`.

The unsigned CI IPA cannot carry a provisioning profile, so it cannot carry this entitlement and cannot complete Sign in with Apple. The button is present in any Firebase-configured build because iOS exposes no public API to read the code-signing entitlement at runtime; if Apple reports the capability error, the app shows an unavailable-build message instead of failing generically. Use a signed build with the capability for testing. This is a build configuration requirement, not a missing-button defect.

### Runtime flow

- The button is Apple's official `SignInWithAppleButton` and requests full name and email.
- On each request, the app generates a random raw nonce, sends Apple the SHA-256 hash, and gives Firebase only the raw nonce. The nonce is cleared after the exchange. Reauthentication also keeps Apple's one-time authorization code in memory only until the pending deletion either uses or discards it.
- Firebase receives `OAuthProvider.appleCredential(withIDToken:rawNonce:fullName:)`.
- Apple returns the person's name only on the first authorization. When present, the app writes it to the Firebase display name and forces an ID-token refresh so Firestore and the invitation name check see it. Later authorizations rely on the stored display name.
- Cancellation restores the signed-out screen without an error banner.
- Apple private relay addresses (`@privaterelay.appleid.com`) are treated as normal verified emails. An administrator must invite that exact relay address, or the person must use the Apple ID email if Apple shared it.
- If Firebase reports that the email already belongs to another provider, the app explains that the person should use their existing method. Automatic provider linking is not implemented; see the limitations below.

## Reauthentication

Deleting a Firebase account requires a recent login. The deletion screen derives the available methods from `providerData` and offers:

| Provider | Action |
|---|---|
| `apple.com` | Official Continue with Apple button; the returned credential is passed to `User.reauthenticate(with:)`. |
| `google.com` | Google sign-in sheet; the credential is passed to `User.reauthenticate(with:)`. |
| `password` | Password field; `EmailAuthProvider.credential` is passed to `User.reauthenticate(with:)`. |

The client records the successful reauthentication time and force-refreshes the ID token. It refuses to start team changes when both that recorded time and the ID token's `authDate` are four minutes old or older. Firebase still enforces its own `requiresRecentLogin` window after that check. A stale session is caught before team writes when the client detects it; if Firebase rejects the final delete anyway, team access has already been updated and the app reports that state plainly instead of claiming a clean deletion. Wrong-password, canceled-provider, network, and recently-expired sessions have distinct messages.

## Account deletion

### Entry points

Deletion is reachable while signed in from:

- **Settings → Delete Account** inside a team workspace.
- **Team Access → Delete Account** when signed in without an open workspace.
- **Verify your email → Delete Account** for a signed-in but unverified account.

An unverified account cannot be an active workspace member under the rules, so its preflight returns an empty plan and deletes only the Firebase account and local data.

### Preflight

The plan is read from the server, not Firestore cache:

1. Read `workspaceUsers/{uid}/memberships`.
2. For each workspace, read the caller's member document and active roster.
3. Identify workspaces where the caller is an active administrator.
4. A workspace **needs handoff** when the caller is its only active administrator and other active members exist.
5. A workspace **becomes unaided** when the caller is the only active member. The team's records remain, but no administrator is left. For these workspaces the preflight also lists active invitation documents so the deletion can cancel them.

Invite listing requires the updated rules, which grant `list` on a team's invites to its active administrators. If any read, including that invite query, fails, deletion stops with a retry message. No local-only deletion path exists.

### Apple token revocation

When the person confirms deletion with Apple, the app keeps the one-time `authorizationCode` from that fresh authorization in memory. After the team batch commits and before deleting the Firebase user, it calls `Auth.auth().revokeToken(withAuthorizationCode:)`. Firebase exchanges the code and asks Apple to revoke the app's tokens; the code is cleared whether the call succeeds or fails and is never logged or persisted. Revoking after the batch means a rejected team handoff does not consume the authorization code.

Revocation is best-effort so it never blocks the account deletion Apple requires. If the person confirmed with a linked password/Google method instead, or Firebase/Apple rejects the revocation call, the Firebase account and team data are still deleted. The signed-out screen then shows manual removal instructions for **Settings → Apple ID → Sign in with Apple**. A server-side retry can be added later if automatic revocation must be guaranteed.

### Sole-administrator handoff

For every workspace that needs handoff, the screen requires an active successor. On confirmation, one atomic Firestore batch:

- promotes the selected member to `admin`;
- sets **every** departing member document to `active: false` and `role: member`, so a former administrator no longer counts as one and a former writer no longer retains a privileged role label;
- deletes every `workspaceUsers/{uid}/memberships/{team}` index;
- for each current membership, deletes the caller's personal watchlist documents for that team;
- deletes the caller's own invite document (`invites/{account email}`) in each team they administer;
- for a team left with no administrator, deletes every active pending invitation listed by the preflight, so a later acceptance cannot add an active member to an unadministered team.

A batch is all-or-nothing. If the rules reject one write (for example, the selected teammate was revoked in another session), nothing changes; the screen reports the failure and offers **Reload Plan**. If the caller is the sole member and administrator, the app warns that the team will have no administrator and shows how many active pending invitations will be canceled; their explicit typed confirmation accepts the remaining consequence that the team has no administrator.

After the team writes succeed, Firebase deletes the authentication account. If Firebase still requires a fresh login at that point, the app reports that team access was already updated, closes the stale workspace, and asks the person to reopen Delete Account from Team Access and confirm their identity again. That failure mode is deliberate and visible rather than silently leaving a half-deleted identity. The app also records a durable local-cleanup journal immediately after the team batch and before Apple revocation or account deletion, so a crash after that point can be retried on the next launch. A crash in the narrow window between the server committing the batch and the journal write is not covered by the journal; it leaves local workspace copies in place while the account still exists.

### What is removed and what is retained

| Removed | Retained |
|---|---|
| Firebase Authentication user, including email/password/Google/Apple provider links | Workspace document, team records, chat, announcements, reports, and history |
| `workspaceUsers/{uid}/memberships/*` index documents | Inactive member document with the display name, role normalized to `member`, and no email address |
| `workspaceUsers/{uid}/watchlists/{team}/teams/*` personal saved teams for current memberships | Authorship references in team records and messages (stored as the Firebase UID) |
| The caller's own `invites/{account email}` record in teams they administer; every active pending invitation in a team left with no administrator | Pending invitations for a team that keeps an administrator, and other inactive invitation records (which still contain the invited email address) |
| Device-local workspace folders for current memberships, attributable legacy SwiftData stores, membership cache, and last-team preference, removed directly and also retried from a durable journal if a removal fails | Team-owned files and records under the team's retention policy |
| Cached Google session | Audit-friendly tombstones and revision history |

The app does not delete team-owned records. It also does not promise to erase an inactive display name from the roster; that is intentionally retained as team history. A team policy can anonymize it later, but no automatic server job does so today.

### Rules boundary

The updated rules:

- accept `apple.com` alongside `google.com` and `password` only when the email is verified and present;
- allow an active administrator to promote an active teammate in `mentor`, `member`, `scout`, or `viewer` to `admin`, and nothing else in that write; a legacy or unknown role cannot be promoted;
- allow a member to leave only by setting `active: false` **and** `role: member`, so a departure cannot leave a live `admin`, `mentor`, `writer`, or other privileged role label on an inactive member;
- allow an active administrator to `list` a team's invitations, while ordinary members cannot enumerate the invite collection;
- allow a coordinator (which includes an active administrator) to delete an invitation, which supports cancellation of the caller's own invite and of pending invites for an unaided team;
- allow a member to delete their own membership index after deactivation, or in the same batch that deactivates the member; an active index cannot be deleted alone;
- allow the owner to read and delete their own personal watchlist entries, even after team access is revoked, so account cleanup works;
- still forbid self-promotion, renaming another member, and any cross-account watchlist access.

The rules cannot count active administrators. The sole-administrator invariant is enforced by the signed-in client's preflight and atomic batch. A direct Firestore client that bypasses the app could still deactivate an administrator without a successor. Treat the client as the product policy and the rules as the authorization boundary; do not present the rules alone as a guarantee of team continuity.

### Verification in this environment

The emulator suite passes 12 tests, including:

- a verified Apple claim reads its workspace, while unverified and email-less Apple claims are denied;
- an administrator can promote an active member, a non-administrator cannot promote anyone, another administrator cannot rename a member;
- an active membership index cannot be deleted alone, while a batch that deactivates the member and deletes the index is accepted;
- a non-administrator cannot list a team's invites, while an active administrator can;
- a non-administrator departure with the old role is rejected; setting `active: false` plus `role: member` is accepted;
- a sole administrator can list and delete active invitations, deactivate with `role: member`, and remove their own index in one batch;
- a revoked member keeps read/delete access only to their personal watchlist, not the workspace.

Run it with:

```bash
firebase emulators:exec --only firestore,auth --project demo-ftcteamhub \
  'node --test firebase/workspace.test.mjs'
```

This is rules coverage with synthetic claims. It does not prove Apple's authorization sheet, Firebase's Apple provider exchange, Apple token revocation, the pending-invite query against a live project, the local cleanup journal on a device, APNs, a real relay address, or a real account deletion.

## Required build and test

### Build checklist

- [ ] Enable Sign in with Apple on the App ID and regenerate the provisioning profile.
- [ ] Configure the Firebase Apple provider with a reviewed Service ID, Team ID, Key ID, and private key, including the Services ID/OAuth code flow needed for token revocation.
- [ ] Verify the administrator invite-list query on a live project. Rules are already deployed to `wild-circuits-team-hub` (2026-12-17), and live workspace creation plus chat query were verified; the invite query filters only on `active`, so it uses the automatic single-field index.
- [ ] Verify every active membership has a `workspaceUsers/{uid}/memberships/{team}` index; the deletion preflight cannot discover an unindexed member document.
- [ ] Bump `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` for the new archive. The current `1.5 (10)` identifies the delivered IPAs and should not be reused for a build containing these features.
- [ ] Build signed and confirm the embedded entitlement with `codesign -d --entitlements :-`.
- [ ] Confirm Apple sign-in completes on the signed build; without the entitlement the app reports the build as unavailable.
- [ ] Run the live matrix below on staging with disposable accounts.

### Live-account test matrix

| Scenario | Expected result |
|---|---|
| New Apple account, share email | Apple sheet completes; Firebase user has `apple.com`; membership/invite works with the shared address. |
| New Apple account, hide email | Relay address is stored; an invitation to that relay address succeeds; no real email is required by the app. |
| Cancel Apple sheet | Returns to the same screen without an error banner or a new user. |
| First Apple authorization with name | Roster and profile show the Apple name; second sign-in retains it. If the profile write or token refresh fails, the app falls back to the token-visible name. |
| Apple email collides with an existing Google/password account | Clear message to use the existing method; no duplicate or silently merged account. |
| Password reauthentication, wrong then right | Wrong password is rejected; correct password enables deletion only after the typed confirmation. |
| Google reauthentication | Google sheet returns the same Firebase UID; deletion proceeds. |
| Apple reauthentication | Apple sheet returns a credential for the same UID; Firebase revokes the Apple token; deletion proceeds without a manual-revocation notice. |
| Apple revocation unavailable | Delete with a linked password method, or force the revocation call to fail; the account still deletes and the sign-in screen shows manual removal instructions. |
| Stale session (> 4 minutes between reauthentication and delete) | Client re-prompts before any team writes. |
| Offline deletion attempt | Preflight fails without deleting anything. |
| Sole administrator with teammates | Deletion is blocked until an active successor in `mentor`, `member`, `scout`, or `viewer` is selected; the successor becomes admin, the caller becomes inactive, and records remain. |
| Sole administrator with only a legacy-role teammate | The screen explains that no promotable successor exists and keeps deletion disabled; no batch is attempted. |
| Sole administrator with no teammates | Explicit warning plus pending-invite count, typed confirmation; active invitations are deleted, the team remains with no administrator, records retained. |
| Sole administrator with a pending invite | The invite document is absent after deletion; opening the old invitation link cannot create an active member. |
| Invite accepted concurrently with deletion | Known race: the preflight snapshot can be stale and the team can keep an active member without an administrator. Test that the UI reports the state; a backend transaction is required for a hard guarantee. |
| Administrator with another administrator | No successor needed; the caller's own invite is removed, other pending invitations remain for the surviving administrator. |
| Non-administrator member | Leaves without a successor; team records remain. |
| Unverified email account | Deletion is available from the verification screen and removes the Firebase user. |
| Two accounts on one device | The first account's local workspace and watchlist are gone; the second sees none of the first's data. |
| Local cleanup journal | Force a cleanup failure (for example, make a workspace file temporarily unremovable); the app still deletes the account, reports that some device copies remain, and removes them on the next launch. |
| Firestore inspection after deletion | Auth user absent; membership index absent; watchlist absent; member document inactive with `role: member`; own/unaided-team active invites absent; records and messages still present. |

## Known limitations of this implementation

- **Apple token revocation is best-effort.** The app calls Firebase's `revokeToken` when deletion uses Apple confirmation. If the person confirms with a linked password/Google method, or the call fails, the account is still deleted and the sign-in screen tells the person to remove the app manually in Settings. Configure the Services ID/OAuth code flow and test the success and failure paths live; add a server-side retry if automatic revocation must be guaranteed.
- **No automatic provider linking.** A verified email collision returns guidance instead of linking Apple to the existing account after reauthentication.
- **Apple first-sign-in naming is best-effort.** Apple returns the name only on the first authorization. The app writes it to the Firebase profile and force-refreshes the ID token so the invite rule sees it. If the profile write or refresh fails, the app falls back to the token-visible name; invitation acceptance can require a retry after the token refreshes.
- **Invitation cleanup is scoped.** The client cancels only **active** invitations in a team that would be left with no administrator, plus the departing administrator's own email invite. Pending invitations in a team that keeps an administrator are left for that administrator, and other inactive invitation documents remain in Firestore with their invited email address because the preflight filters for `active: true`. A team retention policy is still needed for those records.
- **A non-administrator cannot repair a pre-existing orphaned team.** Only an active administrator can list the invite collection, and the deletion UI only performs invite cleanup for an administrator. A mentor is a coordinator and can delete an invite document whose ID they already know, but the app has no mentor enumeration path. If a mentor or member leaves a team that already has no active administrator, the client cannot enumerate its invitations. That state predates this deletion and needs an administrator successor or a server-side cleanup.
- **Local cleanup is best-effort with a retry journal.** The journal is stored in `UserDefaults` immediately after the team batch and before Apple revocation and Firebase account deletion. After deletion, the app also calls the direct remover for the current account, so a failed journal write does not leave that account's copies behind when the filesystem is reachable. A failure is reported on the sign-in, verification, Team Access, or workspace-banner UI and retried at launch, with a visible warning if it still fails. If the app is uninstalled or its container is erased before a retry, the record is lost; a reinstall also removes the app container. Test a forced failure on a signed build.
- **An active member without a membership index is invisible to deletion.** The preflight enumerates `workspaceUsers/{uid}/memberships`. An active admin member document created without that index (manual provisioning, a partial migration, or an earlier cleanup) is not discovered, so no successor or invite cleanup runs for that team. Every membership write must create the index; a server-side owner index or trusted transaction is required for a hard guarantee.
- **Only promotable roles can be successors.** The screen offers `mentor`, `member`, `scout`, and `viewer` teammates, matching the rules. If an active team has only a legacy or unknown role, deletion is blocked with a roster-repair message instead of attempting a batch the rules reject.
- **An unattributed legacy store can remain.** The app removes the per-account legacy stores it can attribute to the Firebase UID or linked Google provider ID, plus the original store when `legacyWorkspaceOwner` matches. A store with no recorded owner is left alone rather than risking another account's data.
- **Stale team-scoped personal data is not enumerable.** Watchlists and local workspace folders are keyed by a team ID discovered from the current membership index. If a membership index was removed earlier, the app cannot enumerate that team's leftover watchlist or local folder. Add a server-side owner index or a collection-group cleanup before claiming complete erasure. The client removes everything it can discover for current memberships.
- **The 500-write batch limit** bounds a single deletion. Normal FTC team sizes are far below it, but a very large personal watchlist plus memberships should be paginated if that changes.
- **Inactive member display names are retained.** Email is never stored in the member document, but the display name remains as roster history.
- **The administrator-count invariant and invite cancellation are client-enforced.** The rules authorize each write but cannot count administrators atomically, so a direct Firestore client can bypass the successor requirement and the cancellation of pending invitations.
- **The preflight is a snapshot, not a transaction.** If a pending invitation is accepted, or a member's role changes, between the preflight and the batch, the plan can be stale. In the worst case a newly accepted member joins just as the sole administrator leaves, and the team ends with an active member but no administrator. The batch rules still validate each individual write, but they cannot preserve a cross-document invariant. A trusted backend transaction that re-reads membership and invitations and performs the deletion is required for a hard guarantee.
- **No live evidence yet.** This environment has no Xcode, Apple Developer account, signing profile, Firebase Apple provider, or live test accounts. The delivered IPAs predate the source changes; the 12-test emulator run is rules coverage, not a device or live-account test.
