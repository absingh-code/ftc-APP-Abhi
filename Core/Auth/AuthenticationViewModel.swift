import AuthenticationServices
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import GoogleSignIn
import SwiftUI

struct TeamAccess: Identifiable, Equatable, Codable {
    let id: String
    let name: String
    let number: Int
    let role: String

    var canEdit: Bool { TeamRoles.canEdit(role) }
    var canCoordinate: Bool { TeamRoles.canCoordinate(role) }
    var roleLabel: String { TeamRoles.title(role) }
}

@MainActor
@Observable
final class AuthenticationViewModel {
    enum AuthState {
        case checking
        case signedOut
        case signingIn
        case verifyEmail(String)
        case membership
        case signedIn(AppUser)
        case error(String)
    }

    private(set) var authState: AuthState = .checking
    private(set) var currentUser: AppUser?
    private(set) var teams: [TeamAccess] = []
    private(set) var team: TeamAccess?
    private(set) var workspace: SharedWorkspace?
    private(set) var membershipError: String?
    private(set) var checkingMembership = false
    private(set) var isGoogleConfigured = false
    private(set) var isEmailConfigured = false
    private(set) var verificationResendAt = Date.distantPast
    private(set) var previousGoogleID: String?
    private(set) var isAppleConfigured = false
    private(set) var accountDeletionNotice: String?
    var isSigningIn: Bool { if case .signingIn = authState { true } else { false } }
    var canDeleteAccount: Bool { backend != nil && Auth.auth().currentUser != nil }

    private var backend: Firestore?
    private var onboarding: (any TeamOnboardingBackend)?
    private(set) var pendingInviteCode: String? = PendingInvite.load()
    /// The team that `open(_:)` last selected. Unit tests assert that onboarding
    /// opens the team it created or joined instead of the last-used team.
    private(set) var requestedTeamID: String?
    private var authListener: AuthStateDidChangeListenerHandle?
    private var membershipListener: ListenerRegistration?
    private var generation = UUID()
    private var restoringAccount = true
    private var emailAuthenticationInProgress = false
    private var verificationSendInProgress = false
    private var verificationCheckInProgress = false
    private var cachedMemberships = false
    private var appleNonce: String?
    private var appleAuthorizationCode: String?
    private var appleTokenRevoked = false
    private var appleFlowInProgress = false
    private var deletingAccount = false
    private var deferredAccessChange: String?
    private var lastReauthenticationAt: Date?
    private(set) var localCleanupWarning: String?

    private struct MembershipSnapshot: Codable {
        let checkedAt: Date
        let teams: [TeamAccess]

        var usable: Bool {
            let age = Date.now.timeIntervalSince(checkedAt)
            return age >= 0 && age <= 12 * 60 * 60
        }
    }

    func restore() {
        guard authListener == nil, case .checking = authState else { return }
        if !AccountLocalData.performScheduledRemovals() {
            localCleanupWarning = "Some device copies from a deleted account couldn’t be removed. Reopen the app to retry, or delete the app to remove its container."
        }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--ui-testing-workspace") {
            let user = AppUser(id: "fixture-member", name: "Taylor Rivera", email: "", role: "Member")
            currentUser = user
            let coordinator = ProcessInfo.processInfo.arguments.contains("--ui-testing-invite")
            team = TeamAccess(id: "fixture", name: "Wild Circuits", number: 36611,
                              role: coordinator ? "admin" : "member")
            authState = .signedIn(user)
            return
        }
        if ProcessInfo.processInfo.arguments.contains("--ui-testing-membership") {
            let user = AppUser(id: "fixture-member", name: "Taylor Rivera",
                               email: "taylor@example.invalid", role: "Member")
            currentUser = user
            authState = .membership
            return
        }
        if ProcessInfo.processInfo.arguments.contains("--ui-testing-verification") {
            authState = .verifyEmail("test@example.invalid")
            return
        }
        if ProcessInfo.processInfo.arguments.contains("--ui-testing-login") {
            isGoogleConfigured = true
            isEmailConfigured = true
            isAppleConfigured = true
            authState = .signedOut
            return
        }
        #endif
        guard let url = Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist"),
              let options = FirebaseOptions(contentsOfFile: url.path),
              options.bundleID == Bundle.main.bundleIdentifier else {
            authState = .signedOut
            return
        }

        if FirebaseApp.app() == nil { FirebaseApp.configure(options: options) }
        let db = Firestore.firestore()
        let settings = db.settings
        settings.cacheSettings = MemoryCacheSettings()
        db.settings = settings
        backend = db
        isEmailConfigured = true
        isAppleConfigured = true
        let callbacks = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        if let clientID = options.clientID, clientID.hasSuffix(".apps.googleusercontent.com"),
           callbacks.contains(where: {
               ($0["CFBundleURLSchemes"] as? [String])?.contains(
                   clientID.split(separator: ".").reversed().joined(separator: ".")) == true
           }) {
            GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
            isGoogleConfigured = true
        }
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                guard let self, !self.emailAuthenticationInProgress, !self.appleFlowInProgress,
                      !self.deletingAccount, user?.uid == Auth.auth().currentUser?.uid else { return }
                await self.receive(user)
            }
        }
    }

    func authenticate(email: String, password: String, create: Bool, name: String? = nil) async throws {
        accountDeletionNotice = nil
        guard backend != nil else { throw WorkspaceError.message("Email sign-in needs a configured build.") }
        guard !emailAuthenticationInProgress else { throw WorkspaceError.message("Sign-in is already in progress.") }
        emailAuthenticationInProgress = true
        defer { emailAuthenticationInProgress = false }
        restoringAccount = false
        let address = email.trimmed.lowercased()
        guard address.contains("@"), !address.contains("/"), !password.isEmpty else {
            throw WorkspaceError.message("Enter your email address and password.")
        }
        let account: FirebaseAuth.User
        do {
            if create {
                account = try await Auth.auth().createUser(withEmail: address, password: password).user
            } else {
                account = try await Auth.auth().signIn(withEmail: address, password: password).user
            }
        } catch {
            let message = create ? "Couldn’t create the account. Check that your password meets the requirements or use your existing sign-in method."
                : "Couldn’t sign in. Check your email, password and connection, or use your existing sign-in method."
            throw WorkspaceError.message(message)
        }
        guard Auth.auth().currentUser?.uid == account.uid else { throw CancellationError() }
        let preferredName = create ? Self.cleanedName(name) : nil
        if let preferredName {
            // Save the name on the Firebase profile so the ID token carries it
            // and a later team join never falls back to "Team member".
            _ = await Self.updateDisplayName(preferredName, for: account)
        }
        if create, !account.isEmailVerified {
            // Complete the initial send before transitioning away from the sign-up form.
            try? await sendVerification()
        }
        await receive(account, preferredName: preferredName)
    }

    func sendPasswordReset(email: String) async throws {
        guard backend != nil else { throw WorkspaceError.message("Account recovery needs a configured build.") }
        let address = email.trimmed.lowercased()
        guard address.contains("@"), !address.contains("/") else {
            throw WorkspaceError.message("Enter your email address.")
        }
        do {
            try await Auth.auth().sendPasswordReset(withEmail: address)
        } catch {
            let code = (error as NSError).code
            if code == AuthErrorCode.userNotFound.rawValue { return }
            throw WorkspaceError.message("Couldn’t request a reset link. Check your connection and try again.")
        }
    }

    func sendVerification() async throws {
        guard backend != nil, let user = Auth.auth().currentUser, !user.isEmailVerified,
              verificationResendAt <= .now, !verificationSendInProgress else {
            throw WorkspaceError.message("A verification email cannot be sent right now. Check your account or wait for the resend timer.")
        }
        verificationSendInProgress = true
        defer { verificationSendInProgress = false }
        verificationResendAt = .now.addingTimeInterval(60)
        do {
            try await user.sendEmailVerification()
        } catch {
            if Auth.auth().currentUser?.uid == user.uid { verificationResendAt = .distantPast }
            throw WorkspaceError.message("Couldn’t send a verification link. Check your connection and try again.")
        }
    }

    func checkEmailVerification() async throws -> Bool {
        guard backend != nil, case .verifyEmail = authState, let account = Auth.auth().currentUser,
              !verificationCheckInProgress, !verificationSendInProgress else { return false }
        verificationCheckInProgress = true
        defer { verificationCheckInProgress = false }
        try await account.reload()
        guard let refreshed = Auth.auth().currentUser, refreshed.uid == account.uid, refreshed.isEmailVerified else { return false }
        _ = try await refreshed.getIDToken(forcingRefresh: true)
        guard Auth.auth().currentUser?.uid == account.uid else { return false }
        await receive(refreshed)
        return true
    }

    func signIn() async {
        accountDeletionNotice = nil
        guard isGoogleConfigured, backend != nil, !isSigningIn else { return }
        restoringAccount = false
        guard let presenter = Self.presentationController() else {
            authState = .error("Open the app and try signing in again.")
            return
        }
        authState = .signingIn
        do {
            let google = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter).user
            guard let token = google.idToken?.tokenString else {
                authState = .error("Google did not return an identity token. Try signing in again.")
                return
            }
            let credential = GoogleAuthProvider.credential(withIDToken: token, accessToken: google.accessToken.tokenString)
            _ = try await Auth.auth().signIn(with: credential)
        } catch {
            let failure = error as NSError
            if failure.domain == "com.google.GIDSignIn", failure.code == -5 {
                authState = .signedOut
            } else {
                GIDSignIn.sharedInstance.signOut()
                authState = .error("Couldn’t sign in. Check your connection and try again.")
            }
        }
    }

    // MARK: - Apple sign-in

    func prepareAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        appleAuthorizationCode = nil
        let raw = AppleNonce.random()
        request.requestedScopes = [.fullName, .email]
        request.nonce = AppleNonce.sha256(raw)
        appleNonce = raw
    }

    func signInWithApple(_ result: Result<ASAuthorization, Error>) async {
        accountDeletionNotice = nil
        guard backend != nil, !isSigningIn, !appleFlowInProgress else { return }
        let rawNonce = appleNonce
        appleNonce = nil
        appleFlowInProgress = true
        restoringAccount = false
        authState = .signingIn
        defer { appleFlowInProgress = false }
        do {
            let (credential, appleName, _) = try Self.appleCredential(result, rawNonce: rawNonce)
            let outcome = try await Auth.auth().signIn(with: credential)
            var savedAppleName = false
            if let appleName {
                savedAppleName = await Self.updateDisplayName(appleName, for: outcome.user)
            }
            // If the profile write failed, keep the local name consistent with the
            // token name the invite rule checks instead of showing an unsaved Apple name.
            await receive(Auth.auth().currentUser ?? outcome.user,
                          preferredName: savedAppleName ? appleName : nil)
        } catch AppleSignInError.cancelled {
            authState = .signedOut
        } catch {
            authState = .error(Self.appleFailureMessage(error))
        }
    }

    private static func appleCredential(_ result: Result<ASAuthorization, Error>,
                                        rawNonce: String?) throws -> (OAuthCredential, String?, String?) {
        if case .failure(let error) = result {
            if let failure = error as? ASAuthorizationError {
                switch failure.code {
                case .canceled:
                    throw AppleSignInError.cancelled
                case .unknown, .notHandled:
                    throw AppleSignInError.message("Apple sign-in isn’t available in this build. Use a signed build with the Sign in with Apple capability.")
                default:
                    break
                }
            }
            throw AppleSignInError.message("Couldn’t complete Apple sign-in. Try again.")
        }
        guard let rawNonce, !rawNonce.isEmpty else { throw AppleSignInError.missingNonce }
        guard case .success(let authorization) = result,
              let apple = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = apple.identityToken,
              let idToken = String(data: tokenData, encoding: .utf8) else {
            throw AppleSignInError.missingCredential
        }
        let name = AppleNonce.displayName(from: apple.fullName)
        let authorizationCode = apple.authorizationCode.flatMap { String(data: $0, encoding: .utf8) }
        let credential = OAuthProvider.appleCredential(withIDToken: idToken, rawNonce: rawNonce,
                                                       fullName: apple.fullName)
        return (credential, name, authorizationCode)
    }

    private static func updateDisplayName(_ name: String, for account: FirebaseAuth.User) async -> Bool {
        let request = account.createProfileChangeRequest()
        request.displayName = String(name.prefix(120))
        do {
            try await request.commitChanges()
            // Refresh so the ID token used by Firestore and invite checks carries the new name.
            do { _ = try await account.getIDToken(forcingRefresh: true) } catch { return false }
            return true
        } catch {
            // Apple returns the name only on first authorization. A failed write
            // leaves the token name in control, so the caller shows that value.
            return false
        }
    }

    /// Trims a person's preferred name and rejects empty or unsafe values.
    static func cleanedName(_ value: String?) -> String? {
        let trimmed = value?.trimmed ?? ""
        guard !trimmed.isEmpty, !ContentSafety.isUnsafe(trimmed) else { return nil }
        return String(trimmed.prefix(120))
    }

    /// Builds a readable name from an email local part. For example,
    /// "taylor.rivera@example.com" becomes "Taylor Rivera". This replaces the
    /// old generic "Team member" label when no name was collected.
    static func fallbackName(from email: String) -> String? {
        let local = email.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: false)
            .first.map { String($0) } ?? ""
        let cleaned = local
            .replacingOccurrences(of: "+", with: " ")
            .replacingOccurrences(of: ".", with: " ")
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: { $0.isWhitespace })
            .map { part -> String in
                guard let first = part.first else { return "" }
                return String(first).uppercased() + String(part.dropFirst())
            }
            .joined(separator: " ")
            .trimmed
        guard !cleaned.isEmpty, cleaned.unicodeScalars.count <= 120, !ContentSafety.isUnsafe(cleaned) else { return nil }
        return cleaned
    }

    /// Picks the display name for a signed-in account. Order: the name the
    /// person just entered (email sign-up or first Apple sign-in), the
    /// provider's display name, a name derived from the email address, and the
    /// generic label only when nothing safe is available.
    static func resolvedDisplayName(preferredName: String?, accountName: String?, email: String) -> String {
        func usable(_ value: String?) -> String? {
            let trimmed = value?.trimmed ?? ""
            guard !trimmed.isEmpty, trimmed.lowercased() != "team member",
                  !ContentSafety.isUnsafe(trimmed) else { return nil }
            return String(trimmed.prefix(120))
        }
        if let preferred = usable(preferredName) { return preferred }
        if let existing = usable(accountName) { return existing }
        if let derived = fallbackName(from: email) { return derived }
        return "Team member"
    }

    private static func appleFailureMessage(_ error: Error) -> String {
        if let failure = error as? AppleSignInError, let text = failure.errorDescription { return text }
        switch (error as NSError).code {
        case AuthErrorCode.operationNotAllowed.rawValue:
            return "Sign in with Apple isn’t enabled for this app. Contact your team administrator."
        case AuthErrorCode.accountExistsWithDifferentCredential.rawValue,
             AuthErrorCode.credentialAlreadyInUse.rawValue:
            return "An account already uses this email. Sign in with your existing method instead."
        case AuthErrorCode.missingOrInvalidNonce.rawValue:
            return "Apple sign-in couldn’t be verified. Sign in again with the current build."
        case AuthErrorCode.networkError.rawValue:
            return "Couldn’t reach the sign-in service. Check your connection and try again."
        default:
            return "Couldn’t sign in with Apple. Check your connection and try again."
        }
    }

    // MARK: - Account reauthentication and deletion

    var reauthenticationMethods: [AccountReauthenticationMethod] {
        guard backend != nil, let account = Auth.auth().currentUser else { return [] }
        let providers = Set(account.providerData.map(\.providerID))
        var methods: [AccountReauthenticationMethod] = []
        if providers.contains(AccountReauthenticationMethod.apple.rawValue) { methods.append(.apple) }
        if providers.contains(AccountReauthenticationMethod.google.rawValue) { methods.append(.google) }
        if providers.contains(AccountReauthenticationMethod.password.rawValue), account.email != nil {
            methods.append(.password)
        }
        return methods
    }

    func reauthenticateWithPassword(_ password: String) async throws {
        guard let account = Auth.auth().currentUser, let email = account.email else {
            throw AccountDeletionError.noAccount
        }
        guard !password.isEmpty else {
            throw AccountDeletionError.message("Enter your password.")
        }
        do {
            _ = try await account.reauthenticate(with: EmailAuthProvider.credential(withEmail: email, password: password))
            _ = try? await account.getIDToken(forcingRefresh: true)
            lastReauthenticationAt = .now
        } catch {
            switch (error as NSError).code {
            case AuthErrorCode.wrongPassword.rawValue, AuthErrorCode.invalidCredential.rawValue:
                throw AccountDeletionError.message("That password didn’t match. Try again.")
            case AuthErrorCode.requiresRecentLogin.rawValue:
                throw AccountDeletionError.reauthenticationRequired
            default:
                throw AccountDeletionError.message("Couldn’t confirm your password. Check your connection and try again.")
            }
        }
    }

    func reauthenticateWithGoogle() async throws {
        guard backend != nil, let account = Auth.auth().currentUser else {
            throw AccountDeletionError.noAccount
        }
        guard let presenter = Self.presentationController() else {
            throw AccountDeletionError.message("Open the app and try again.")
        }
        do {
            let google = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter).user
            guard let token = google.idToken?.tokenString else {
                throw AccountDeletionError.message("Google did not return an identity token. Try again.")
            }
            _ = try await account.reauthenticate(with: GoogleAuthProvider.credential(
                withIDToken: token, accessToken: google.accessToken.tokenString))
            _ = try? await account.getIDToken(forcingRefresh: true)
            lastReauthenticationAt = .now
        } catch let error as AccountDeletionError {
            throw error
        } catch {
            let failure = error as NSError
            if failure.domain == "com.google.GIDSignIn", failure.code == -5 {
                throw AppleSignInError.cancelled
            }
            throw AccountDeletionError.message("Couldn’t confirm Google sign-in. Check your connection and try again.")
        }
    }

    func reauthenticateWithApple(_ result: Result<ASAuthorization, Error>) async throws {
        guard backend != nil, let account = Auth.auth().currentUser else {
            throw AccountDeletionError.noAccount
        }
        let rawNonce = appleNonce
        appleNonce = nil
        appleAuthorizationCode = nil
        do {
            let (credential, _, authorizationCode) = try Self.appleCredential(result, rawNonce: rawNonce)
            _ = try await account.reauthenticate(with: credential)
            _ = try? await account.getIDToken(forcingRefresh: true)
            lastReauthenticationAt = .now
            appleAuthorizationCode = authorizationCode
            // A fresh Apple authorization issues a new token that still needs revocation.
            appleTokenRevoked = false
        } catch AppleSignInError.cancelled {
            throw AppleSignInError.cancelled
        } catch let error as AccountDeletionError {
            throw error
        } catch {
            throw AccountDeletionError.message(Self.appleFailureMessage(error))
        }
    }

    func loadAccountDeletionPlan() async throws -> AccountDeletionPlan {
        guard let db = backend else { throw AccountDeletionError.notConfigured }
        guard let account = Auth.auth().currentUser else { throw AccountDeletionError.noAccount }
        // An unverified account cannot be an active workspace member under the rules.
        guard account.isEmailVerified else { return AccountDeletionPlan(workspaces: []) }
        guard let user = currentUser, account.uid == user.id else {
            throw AccountDeletionError.noAccount
        }
        let index = db.collection("workspaceUsers").document(user.id).collection("memberships")
        let memberships: [QueryDocumentSnapshot]
        do {
            memberships = try await index.getDocuments(source: .server).documents
        } catch {
            throw AccountDeletionError.message("Couldn’t check your team access. Connect to the internet and try again.")
        }
        var workspaces: [AccountDeletionWorkspace] = []
        for membership in memberships {
            let teamID = membership.documentID
            let tenant = db.collection("workspaces").document(teamID)
            do {
                let member = try await tenant.collection("members").document(user.id)
                    .getDocument(source: .server)
                guard member.exists else { continue }
                guard let active = member.get("active") as? Bool else {
                    throw AccountDeletionError.message("A team membership is missing its active state. Ask a team administrator to repair it before deleting this account.")
                }
                guard active else { continue }
                guard let role = member.get("role") as? String, !role.isEmpty else {
                    throw AccountDeletionError.message("A team membership is missing its role. Ask a team administrator to repair it before deleting this account.")
                }
                let infoSnapshot = try await tenant.getDocument(source: .server)
                let info = infoSnapshot.data() ?? [:]
                let roster = try await tenant.collection("members")
                    .whereField("active", isEqualTo: true).getDocuments(source: .server)
                let people = roster.documents.compactMap { document -> AppUser? in
                    guard document.documentID != user.id,
                          let name = document.get("name") as? String,
                          let role = document.get("role") as? String else { return nil }
                    return AppUser(id: document.documentID, name: name, email: "", role: role)
                }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
                let number = info["number"] as? Int ?? 0
                var pendingInvites: [String] = []
                if role == "admin", people.isEmpty {
                    do {
                        pendingInvites = try await tenant.collection("invites")
                            .whereField("active", isEqualTo: true)
                            .getDocuments(source: .server).documents.map(\.documentID)
                    } catch {
                        throw AccountDeletionError.message("Couldn’t check pending invitations. Connect and try again.")
                    }
                }
                workspaces.append(AccountDeletionWorkspace(
                    id: teamID,
                    name: info["name"] as? String ?? "Team \(number)",
                    number: number,
                    role: role,
                    activeMembers: people,
                    pendingInvites: pendingInvites
                ))
            } catch let error as AccountDeletionError {
                throw error
            } catch {
                throw AccountDeletionError.message("Couldn’t verify your role in every team. Connect and try again.")
            }
        }
        return AccountDeletionPlan(workspaces: workspaces.sorted { ($0.number, $0.id) < ($1.number, $1.id) },
                                   membershipIDs: memberships.map(\.documentID))
    }

    func deleteAccount(successorIDs: [String: String]) async throws {
        guard !deletingAccount else {
            throw AccountDeletionError.message("Account deletion is already in progress.")
        }
        guard let db = backend else { throw AccountDeletionError.notConfigured }
        guard let account = Auth.auth().currentUser else { throw AccountDeletionError.noAccount }
        deletingAccount = true
        var teamChangesCommitted = false
        var failureAfterCommit: String?
        defer {
            deletingAccount = false
            if teamChangesCommitted {
                if Auth.auth().currentUser == nil {
                    reset()
                    authState = .signedOut
                } else {
                    accessChanged(failureAfterCommit ?? deferredAccessChange
                        ?? "Your team access was updated, but the account wasn’t deleted. Open Delete Account again to finish.")
                }
                deferredAccessChange = nil
            } else if let message = deferredAccessChange {
                deferredAccessChange = nil
                accessChanged(message)
            }
        }
        let token: AuthTokenResult
        do {
            token = try await account.getIDTokenResult()
        } catch {
            throw AccountDeletionError.reauthenticationRequired
        }
        // Firebase normally advances authDate on reauthentication. Keep a local
        // timestamp as well so an SDK refresh delay cannot make a just-confirmed
        // identity unusable; Firebase still enforces its own recent-login window.
        let tokenAge = Date.now.timeIntervalSince(token.authDate)
        let localAge = lastReauthenticationAt.map { Date.now.timeIntervalSince($0) } ?? .infinity
        guard tokenAge < 4 * 60 || localAge < 4 * 60 else {
            throw AccountDeletionError.reauthenticationRequired
        }

        let userID = account.uid
        let accountEmail = account.email?.lowercased()
        // The legacy per-account store and owner key can use the Google provider ID.
        let legacyIDs = account.providerData.filter { $0.providerID == "google.com" }.map(\.uid)
        var plan = AccountDeletionPlan(workspaces: [])
        if account.isEmailVerified {
            guard let user = currentUser, account.uid == user.id else {
                throw AccountDeletionError.noAccount
            }
            plan = try await loadAccountDeletionPlan()
        }
        let index = db.collection("workspaceUsers").document(userID).collection("memberships")
        let membershipIDs = plan.membershipIDs
        for workspace in plan.handoffs {
            guard let successor = successorIDs[workspace.id],
                  workspace.eligibleSuccessors.contains(where: { $0.id == successor }) else {
                throw AccountDeletionError.ownershipHandoffRequired(plan.handoffs.map(\.name))
            }
        }

        // The plan carries every index it read; keep the active-workspace union as
        // well so a no-index member document still gets its local folder cleaned.
        let managedTeamIDs = Array(Set(membershipIDs + plan.workspaces.map(\.id)))

        // Personal saved teams are not team-owned records; remove them in the same batch.
        var watchlistDocuments: [DocumentReference] = []
        for teamID in managedTeamIDs {
            let saved = db.collection("workspaceUsers").document(userID)
                .collection("watchlists").document(teamID).collection("teams")
            do {
                watchlistDocuments.append(contentsOf: try await saved.getDocuments(source: .server)
                    .documents.map(\.reference))
            } catch {
                throw AccountDeletionError.message("Couldn’t read your saved teams, so the account was not deleted. Connect and try again.")
            }
        }

        let batch = db.batch()
        for workspace in plan.workspaces {
            let team = db.collection("workspaces").document(workspace.id)
            let member = team.collection("members").document(userID)
            if workspace.needsOwnershipHandoff, let successor = successorIDs[workspace.id] {
                batch.updateData(["role": "admin"],
                                 forDocument: team.collection("members").document(successor))
            }
            // Every departing member becomes an inactive member-role roster entry.
            batch.updateData(["active": false, "role": "member", "revokedAt": FieldValue.serverTimestamp()], forDocument: member)

            // An administrator can remove the invite record that carries their own email.
            // A team left with no administrator also cancels every pending invitation, so a
            // later acceptance cannot create a member without an administrator.
            var inviteIDs = Set(workspace.pendingInvites)
            if workspace.isAdministrator, let accountEmail { inviteIDs.insert(accountEmail) }
            for inviteID in inviteIDs {
                batch.deleteDocument(team.collection("invites").document(inviteID))
            }
        }
        for teamID in managedTeamIDs {
            batch.deleteDocument(index.document(teamID))
        }
        for document in watchlistDocuments {
            batch.deleteDocument(document)
        }
        if !plan.workspaces.isEmpty || !managedTeamIDs.isEmpty || !watchlistDocuments.isEmpty {
            do {
                try await batch.commit()
                teamChangesCommitted = true
            } catch {
                throw AccountDeletionError.message("Couldn’t hand off or leave your teams, so the account was not deleted. Reload and try again.")
            }
        }

        // Write the local-cleanup journal as soon as the team changes are durable,
        // before Apple revocation, so a crash or network failure cannot strand
        // local copies after the Firebase user is gone.
        AccountLocalData.scheduleRemoval(projectID: db.app.options.projectID ?? "", uid: userID,
                                         legacyIDs: legacyIDs, teamIDs: managedTeamIDs)

        // Revoke only after the team changes commit, so a failed batch does not
        // consume the Apple authorization code. A revocation failure does not
        // block the account deletion Apple requires; the sign-in screen explains it.
        let hasAppleProvider = account.providerData.contains { $0.providerID == "apple.com" }
        var appleRevocationFailed = false
        if hasAppleProvider {
            if appleTokenRevoked {
                // An earlier attempt in this session already revoked the token.
                appleRevocationFailed = false
            } else if let authorizationCode = appleAuthorizationCode {
                appleAuthorizationCode = nil
                do {
                    try await Auth.auth().revokeToken(withAuthorizationCode: authorizationCode)
                    appleTokenRevoked = true
                } catch {
                    appleRevocationFailed = true
                }
            } else {
                // The person confirmed with a linked password/Google method, so
                // Firebase has no fresh Apple authorization code to revoke.
                appleRevocationFailed = true
            }
        }

        do {
            try await account.delete()
        } catch {
            if (error as NSError).code == AuthErrorCode.requiresRecentLogin.rawValue {
                failureAfterCommit = "Your team access was updated, but Firebase needs a fresh sign-in before the account can be deleted. Open Delete Account again and confirm your identity."
                throw AccountDeletionError.message(failureAfterCommit ?? "")
            }
            failureAfterCommit = "Your team access was updated, but the account couldn’t be deleted. Open Delete Account again to finish."
            throw AccountDeletionError.message(failureAfterCommit ?? "")
        }

        // Release the SwiftData container before deleting its files on disk. Remove
        // the current account directly even if the journal write failed; the journal
        // remains the crash/retry path for other pending records.
        closeWorkspace()
        let directCleanupSucceeded = AccountLocalData.remove(
            projectID: db.app.options.projectID ?? "", uid: userID,
            legacyIDs: legacyIDs, teamIDs: managedTeamIDs
        )
        if !directCleanupSucceeded {
            // Try once more to retain a retry record before the process can exit.
            _ = AccountLocalData.scheduleRemoval(projectID: db.app.options.projectID ?? "", uid: userID,
                                                 legacyIDs: legacyIDs, teamIDs: managedTeamIDs)
        }
        let journalCleanupSucceeded = AccountLocalData.performScheduledRemovals()
        let localCleanupSucceeded = directCleanupSucceeded && journalCleanupSucceeded
        // The post-deletion notice carries any cleanup failure for this attempt;
        // a later launch will surface a persistent warning if a record remains.
        localCleanupWarning = nil
        GIDSignIn.sharedInstance.signOut()
        // The deleted account's pending invite must not carry over to the next
        // account that signs in on this device.
        clearPendingInvite()
        reset()
        verificationResendAt = .distantPast
        authState = .signedOut
        var notices: [String] = []
        if appleRevocationFailed {
            notices.append("Apple access couldn’t be revoked automatically. Remove Team Hub in Settings → Apple ID → Sign in with Apple.")
        }
        if !localCleanupSucceeded {
            notices.append("Some device copies couldn’t be removed automatically. Reopen the app while signed out to retry, or delete the app to remove its container.")
        }
        if !notices.isEmpty {
            accountDeletionNotice = "Your account was deleted. " + notices.joined(separator: " ")
        }
    }

    func dismissAccountDeletionNotice() {
        accountDeletionNotice = nil
    }

    func dismissLocalCleanupWarning() {
        localCleanupWarning = nil
    }

    func discardAppleReauthenticationCode() {
        appleAuthorizationCode = nil
    }

    func signOut() {
        guard backend != nil else { return }
        do {
            try Auth.auth().signOut()
            appleNonce = nil
            appleAuthorizationCode = nil
            appleTokenRevoked = false
            accountDeletionNotice = nil
            GIDSignIn.sharedInstance.signOut()
            if let id = currentUser?.id { removeMembershipSnapshot(uid: id) }
            restoringAccount = false
            // A pending invite belongs to the session that opened the link; a
            // different account signing in on this device must not inherit it.
            clearPendingInvite()
            reset()
            verificationResendAt = .distantPast
            authState = .signedOut
        } catch {
            membershipError = "Couldn’t sign out. Try again."
        }
    }

    func switchTeam() {
        closeWorkspace()
        authState = .membership
        Task { await refreshMemberships(autoSelect: false) }
    }

    func refreshMemberships(autoSelect: Bool = true) async {
        // Wait for an in-flight refresh instead of skipping it. Onboarding calls
        // this right after a write and must see the new team.
        var waits = 0
        while checkingMembership && waits < 100 && !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(50))
            waits += 1
        }
        guard !checkingMembership, let user = currentUser, let provider = activeOnboarding() else { return }
        let request = generation
        checkingMembership = true
        membershipError = nil
        defer { if generation == request { checkingMembership = false } }
        do {
            let result = try await provider.loadMemberships(uid: user.id)
            guard request == generation else { return }
            teams = result.sorted { ($0.number, $0.id) < ($1.number, $1.id) }
            cachedMemberships = false
            if backend != nil, let url = try? membershipURL(uid: user.id),
               let data = try? JSONEncoder().encode(MembershipSnapshot(checkedAt: .now, teams: teams)) {
                try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            }
            if autoSelect { openPreferredTeam(uid: user.id) }
        } catch {
            guard request == generation else { return }
            if restoringAccount, Self.isConnectivityFailure(error), backend != nil,
               let url = try? membershipURL(uid: user.id),
               let data = try? Data(contentsOf: url),
               let cache = try? JSONDecoder().decode(MembershipSnapshot.self, from: data), cache.usable {
                teams = cache.teams
                cachedMemberships = true
                if autoSelect { openPreferredTeam(uid: user.id) }
                if workspace != nil { return }
            }
            membershipError = "Couldn’t verify your team access. Connect to the internet and retry."
        }
    }

    private func membershipURL(uid: String) throws -> URL {
        let folder = try WorkspaceStore.sharedFolder(project: backend?.app.options.projectID ?? "",
                                                     team: "membership-directory:", uid: uid)
        return folder.appendingPathComponent("memberships.json")
    }

    private func removeMembershipSnapshot(uid: String) {
        if let url = try? membershipURL(uid: uid) { try? FileManager.default.removeItem(at: url) }
    }

    private func openPreferredTeam(uid: String) {
        let preferred = UserDefaults.standard.string(forKey: "last-team-" + uid)
        if let choice = teams.first(where: { $0.id == preferred }) ?? (teams.count == 1 ? teams.first : nil) {
            open(choice)
        }
    }

    nonisolated static func workspaceCode(_ input: String) -> String? {
        let code = input.trimmed.lowercased()
        guard code.range(of: "^[a-z0-9-]{4,64}$", options: .regularExpression) != nil else { return nil }
        return code
    }

    private func activeOnboarding() -> (any TeamOnboardingBackend)? {
        if let onboarding { return onboarding }
        guard let backend else { return nil }
        return FirestoreTeamOnboardingBackend(db: backend)
    }

    /// Parses `ftcteamhub://join?code=<workspace code>` and
    /// `ftcteamhub://join/<workspace code>` invite links.
    nonisolated static func inviteCode(from url: URL) -> String? {
        guard url.scheme?.lowercased() == "ftcteamhub", url.host?.lowercased() == "join" else { return nil }
        let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?
            .first(where: { $0.name.lowercased() == "code" })?.value
        let path = url.pathComponents.first(where: { $0 != "/" })
        return workspaceCode(query ?? path ?? "")
    }

    /// Stores a valid invite code until a verified account accepts it, so the
    /// code survives sign-in, sign-up and app relaunches.
    @discardableResult
    func handleInviteLink(_ url: URL) -> Bool {
        guard let code = Self.inviteCode(from: url) else { return false }
        pendingInviteCode = code
        PendingInvite.save(code)
        if case .signedIn = authState { switchTeam() }
        return true
    }

    func clearPendingInvite() {
        pendingInviteCode = nil
        PendingInvite.clear()
    }

    private static func isConnectivityFailure(_ error: Error) -> Bool {
        let failure = error as NSError
        return (failure.domain == NSURLErrorDomain && failure.code == NSURLErrorNotConnectedToInternet)
            || (failure.domain == "FIRFirestoreErrorDomain" && [4, 14].contains(failure.code))
    }

    /// Creates a new private workspace and makes the caller its first
    /// administrator. The workspace, member and membership index are written
    /// in one batch; Firestore rules require all three and reject an existing
    /// workspace code.
    func createTeam(name: String, number: String, code: String) async throws {
        guard let service = activeOnboarding(), let user = currentUser,
              service.signedInUserID == user.id, service.isEmailVerified else {
            throw WorkspaceError.message("Sign in with a verified email before creating a team.")
        }
        let teamName = name.trimmed
        // Firestore rules size strings as Unicode scalars, not grapheme clusters.
        guard !teamName.isEmpty, teamName.unicodeScalars.count <= 80 else {
            throw WorkspaceError.message("Enter a team name up to 80 characters.")
        }
        try ContentSafety.validate(teamName, field: .teamName)
        let digits = number.trimmed
        guard digits.allSatisfy(\.isNumber), let teamNumber = Int(digits), (1...999_999).contains(teamNumber) else {
            throw WorkspaceError.message("Enter an FTC team number from 1 to 999999.")
        }
        guard let workspaceID = Self.workspaceCode(code) else {
            throw WorkspaceError.message("Use a workspace code of 4 to 64 lowercase letters, numbers or hyphens.")
        }
        do {
            try await service.createWorkspace(code: workspaceID, name: teamName, number: teamNumber,
                                              uid: user.id, memberName: String(user.name.prefix(120)))
        } catch {
            if Self.isConnectivityFailure(error) {
                throw WorkspaceError.message("Couldn’t reach the team service. Check your connection and try again.")
            }
            let failure = error as NSError
            if failure.domain == "FIRFirestoreErrorDomain" && failure.code == 7 {
                throw WorkspaceError.message("Couldn’t create the team. Choose a different workspace code and try again.")
            }
            throw WorkspaceError.message("Couldn’t create the team. Try again.")
        }
        clearPendingInvite()
        await refreshMemberships(autoSelect: false)
        if let created = teams.first(where: { $0.id == workspaceID }) {
            open(created)
        } else if membershipError == nil {
            membershipError = "The team was created, but its access could not be loaded. Tap Check Team Access Again."
        }
    }

    func acceptInvite(_ input: String) async throws {
        guard let service = activeOnboarding(), let user = currentUser,
              service.signedInUserID == user.id, service.isEmailVerified,
              !user.email.isEmpty, !user.email.contains("/"),
              let key = Self.workspaceCode(input) else {
            throw WorkspaceError.message("Enter the workspace code for your verified email.")
        }
        do {
            let invite = try await service.loadInvite(code: key, email: user.email)
            guard let invite, invite.active else {
                throw WorkspaceError.message("There’s no active invitation for this email and workspace code.")
            }
            guard let role = invite.role, TeamRoles.invitable.contains(role) else {
                throw WorkspaceError.message("This invitation isn’t valid. Ask an administrator to send a new one.")
            }
            // A teammate who already has access must not overwrite their role or
            // membership document. Refresh and open the team instead.
            let existing = try await service.loadMember(code: key, uid: user.id)
            if existing?.active == true {
                await refreshMemberships(autoSelect: false)
                if let current = teams.first(where: { $0.id == key }) {
                    open(current)
                } else if membershipError == nil {
                    membershipError = "You already have access to this team. Tap Check Team Access Again."
                }
                return
            }
            // The Firestore join rule compares the member name with the ID token
            // name. Make sure an older account's token carries the same resolved
            // name before the batch is written.
            if let account = Auth.auth().currentUser, account.uid == user.id, account.displayName != user.name {
                _ = await Self.updateDisplayName(user.name, for: account)
            }
            try await service.joinWorkspace(code: key, email: user.email, uid: user.id,
                                            name: user.name, role: role)
        } catch let error as WorkspaceError {
            throw error
        } catch {
            if Self.isConnectivityFailure(error) {
                throw WorkspaceError.message("Couldn’t reach the team service. Check your connection and try again.")
            }
            let failure = error as NSError
            if failure.domain == "FIRFirestoreErrorDomain" && failure.code == 7 {
                throw WorkspaceError.message("Couldn’t accept this invitation. It may have expired or changed. Ask an administrator to resend it, then try again.")
            }
            throw WorkspaceError.message("Couldn’t accept the invitation. Try again.")
        }
        clearPendingInvite()
        // Open the team that was just joined, not the last-used team.
        await refreshMemberships(autoSelect: false)
        if let accepted = teams.first(where: { $0.id == key }) {
            open(accepted)
        } else if membershipError == nil {
            membershipError = "The invitation was accepted, but the team could not be loaded. Tap Check Team Access Again."
        }
    }

    func open(_ access: TeamAccess) {
        guard let current = currentUser, teams.contains(access) else { return }
        requestedTeamID = access.id
        guard let db = backend else { return }
        // Coordinator finance data is never reopened from the 12-hour offline
        // membership cache: an online role check is required first.
        if cachedMemberships, access.canCoordinate {
            membershipError = "Connect to the internet and tap Check Team Access Again to open this coordinator workspace. Finance access is verified online."
            return
        }
        closeWorkspace()
        do {
            let shared = try SharedWorkspace(db: db, team: access, uid: current.id, displayName: current.name)
            if cachedMemberships, !shared.recordsReady {
                shared.stop()
                membershipError = "This workspace hasn’t been saved on this device yet. Connect and try again."
                return
            }
            workspace = shared
            team = access
            UserDefaults.standard.set(access.id, forKey: "last-team-" + current.id)
            authState = .signedIn(current)
            let listener = shared.tenant.collection("members").document(current.id)
            membershipListener = listener.addSnapshotListener { [weak self, weak shared] snapshot, error in
                Task { @MainActor in
                    guard let self, let shared, self.workspace === shared else { return }
                    if let snapshot, !snapshot.metadata.isFromCache {
                        if snapshot.get("active") as? Bool != true {
                            self.accessChanged("Your access to this team was revoked.")
                        } else if let role = snapshot.get("role") as? String, role != access.role {
                            self.accessChanged("Your team role changed. Reopen the workspace to continue.")
                        }
                    } else if (error as NSError?)?.code == 7 {
                        self.accessChanged("Your team access is no longer available.")
                    }
                }
            }
        } catch {
            membershipError = "Couldn’t open the team’s records on this device. Try again."
        }
    }

    private func receive(_ account: FirebaseAuth.User?, preferredName: String? = nil) async {
        // Keep a post-deletion manual-revocation notice visible while signed out;
        // a real sign-in clears it.
        if account != nil { accountDeletionNotice = nil }
        if let account, account.uid == currentUser?.id { return }
        reset()
        guard let account else {
            authState = .signedOut
            return
        }
        guard let email = account.email else {
            try? Auth.auth().signOut()
            authState = .error("Use an account with a verified email address to join a team.")
            return
        }
        guard account.isEmailVerified else {
            authState = .verifyEmail(email)
            return
        }
        let displayName = Self.resolvedDisplayName(preferredName: preferredName,
                                                   accountName: account.displayName,
                                                   email: email)
        if account.displayName != displayName {
            // Older email accounts have no profile name. Save the derived name
            // and refresh the ID token so rosters and invite joins use it.
            _ = await Self.updateDisplayName(displayName, for: account)
        }
        currentUser = AppUser(id: account.uid, name: displayName,
                              email: email.lowercased(), role: "", profileImageURL: account.photoURL?.absoluteString)
        previousGoogleID = account.providerData.first { $0.providerID == "google.com" }?.uid
        authState = .membership
        await refreshMemberships()
    }

    private func accessChanged(_ message: String) {
        if deletingAccount {
            deferredAccessChange = message
            return
        }
        if let uid = currentUser?.id { removeMembershipSnapshot(uid: uid) }
        cachedMemberships = false
        closeWorkspace()
        teams = []
        authState = .membership
        membershipError = message
    }

    private func closeWorkspace() {
        membershipListener?.remove()
        membershipListener = nil
        workspace?.stop()
        workspace = nil
        team = nil
    }

    private func reset() {
        closeWorkspace()
        deferredAccessChange = nil
        lastReauthenticationAt = nil
        appleNonce = nil
        appleAuthorizationCode = nil
        appleTokenRevoked = false
        generation = UUID()
        currentUser = nil
        previousGoogleID = nil
        teams = []
        membershipError = nil
        checkingMembership = false
        cachedMemberships = false
        requestedTeamID = nil
    }

    #if DEBUG
    /// Test seam: signs the view model in as `user` and routes onboarding
    /// reads and writes to `service` instead of Firestore.
    func installOnboardingForTesting(user: AppUser, service: any TeamOnboardingBackend) {
        reset()
        currentUser = user
        onboarding = service
        authState = .membership
    }
    #endif

    private static func presentationController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let root = scenes.first(where: { $0.activationState == .foregroundActive })?
            .windows.first(where: { $0.isKeyWindow })?.rootViewController else { return nil }
        var presenter = root
        while let presented = presenter.presentedViewController { presenter = presented }
        return presenter
    }
}

/// Keeps an invite link's workspace code across sign-in, sign-up and relaunches.
enum PendingInvite {
    static let key = "pending-invite-code"
    static func save(_ code: String) { UserDefaults.standard.set(code, forKey: key) }
    static func load() -> String? { UserDefaults.standard.string(forKey: key) }
    static func clear() { UserDefaults.standard.removeObject(forKey: key) }
}
