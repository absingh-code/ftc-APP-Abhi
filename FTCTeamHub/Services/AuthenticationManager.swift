import Foundation
import SwiftData
import CryptoKit
import Observation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import UIKit

@MainActor
@Observable
final class AuthenticationManager {
    private(set) var currentUser: AppUser?
    var errorMessage: String?
    private(set) var pendingApprovalUID: String?

    private let modelContext: ModelContext
    private let syncService: FirebaseSyncService?

    init(modelContext: ModelContext, syncService: FirebaseSyncService? = nil) {
        self.modelContext = modelContext
        self.syncService = syncService
    }

    func restoreSession() async {
        guard let user = Auth.auth().currentUser else { return }
        _ = await finishSignIn(user, preferredName: user.displayName, role: .builder, avatarColor: .blue)
    }

    func signUp(name: String, email: String, password: String, role: TeamRole, avatarColor: AvatarColor) async {
        errorMessage = nil
        pendingApprovalUID = nil
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanName.isEmpty, cleanEmail.contains("@"), password.count >= 6 else {
            errorMessage = "Enter your name, a valid email, and a password of at least 6 characters."
            return
        }
        do {
            let result = try await Auth.auth().createUser(withEmail: cleanEmail, password: password)
            _ = await finishSignIn(result.user, preferredName: cleanName, role: role, avatarColor: avatarColor)
        } catch { errorMessage = Self.message(for: error) }
    }

    func signIn(email: String, password: String) async {
        errorMessage = nil
        pendingApprovalUID = nil
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard cleanEmail.contains("@"), !password.isEmpty else {
            errorMessage = "Enter your email and password."
            return
        }
        do {
            let result = try await Auth.auth().signIn(withEmail: cleanEmail, password: password)
            _ = await finishSignIn(result.user, preferredName: result.user.displayName, role: .builder, avatarColor: .blue)
        } catch { errorMessage = Self.message(for: error) }
    }

    func signInWithGoogle(presenting viewController: UIViewController) async {
        errorMessage = nil
        pendingApprovalUID = nil
        do {
            // Prefer CLIENT_ID from GoogleService-Info.plist (via FirebaseApp options)
            // so Info.plist / project.yml can never drift from the Firebase project.
            if let clientID = FirebaseApp.app()?.options.clientID, !clientID.isEmpty {
                GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
            }
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: viewController)
            guard let token = result.user.idToken?.tokenString else {
                errorMessage = "Google sign-in did not return an ID token. Try again."
                return
            }
            let credential = GoogleAuthProvider.credential(withIDToken: token, accessToken: result.user.accessToken.tokenString)
            let authResult = try await Auth.auth().signIn(with: credential)
            _ = await finishSignIn(authResult.user, preferredName: result.user.profile?.name ?? authResult.user.displayName, role: .builder, avatarColor: .blue)
        } catch {
            errorMessage = Self.message(for: error)
        }
    }

    @discardableResult
    private func finishSignIn(_ firebaseUser: User, preferredName: String?, role: TeamRole, avatarColor: AvatarColor) async -> Bool {
        do {
            let doc = try await Firestore.firestore().collection("teamMembers").document(firebaseUser.uid).getDocument()
            guard doc.data()?["active"] as? Bool == true else {
                pendingApprovalUID = firebaseUser.uid
                try? Auth.auth().signOut()
                currentUser = nil
                errorMessage = "This account isn't approved yet. Ask your team admin to add your Firebase UID to teamMembers and set active to true."
                return false
            }
        } catch {
            try? Auth.auth().signOut()
            currentUser = nil
            errorMessage = "Couldn't verify team access. Check your connection and Firestore rules."
            return false
        }

        let email = (firebaseUser.email ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard email.contains("@") else {
            try? Auth.auth().signOut()
            errorMessage = "Your account did not provide a valid email address."
            return false
        }

        let id = Self.stableID(email)
        let descriptor = FetchDescriptor<AppUser>(predicate: #Predicate { $0.email == email })
        let existing = (try? modelContext.fetch(descriptor))?.first
        let chosenName = preferredName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = (chosenName?.isEmpty == false ? chosenName! : email.components(separatedBy: "@").first ?? "Team Member")
        let user = existing ?? AppUser(id: id, email: email, name: name, role: role, avatarColor: avatarColor, passwordHash: "")
        user.id = id
        user.email = email
        if let chosenName, !chosenName.isEmpty { user.name = chosenName }
        user.passwordHash = ""
        user.isLogged = true
        if existing == nil { modelContext.insert(user) }
        do { try modelContext.save() } catch {
            try? Auth.auth().signOut()
            currentUser = nil
            errorMessage = "Your profile couldn't be saved on this device."
            return false
        }
        currentUser = user
        pendingApprovalUID = nil
        syncService?.pushUser(user)
        return true
    }

    func signOut() {
        currentUser?.isLogged = false
        try? modelContext.save()
        try? Auth.auth().signOut()
        currentUser = nil
        errorMessage = nil
        pendingApprovalUID = nil
    }

    private static func stableID(_ email: String) -> UUID {
        var b = Array(SHA256.hash(data: Data(email.utf8)).prefix(16))
        b[6] = (b[6] & 0x0f) | 0x50
        b[8] = (b[8] & 0x3f) | 0x80
        return UUID(uuid: (b[0],b[1],b[2],b[3],b[4],b[5],b[6],b[7],b[8],b[9],b[10],b[11],b[12],b[13],b[14],b[15]))
    }

    private static func message(for error: Error) -> String {
        let ns = error as NSError
        // Google Sign-In cancellation
        if ns.domain == "com.google.GIDSignIn", ns.code == -5 {
            return "Google sign-in was cancelled."
        }
        switch AuthErrorCode(rawValue: ns.code) {
        case .emailAlreadyInUse: return "An account with this email already exists. Sign in instead."
        case .invalidEmail: return "That email address doesn't look valid."
        case .weakPassword: return "Choose a stronger password with at least 6 characters."
        case .wrongPassword, .invalidCredential, .userNotFound: return "The email or password is incorrect."
        case .networkError: return "Network error. Check your connection and try again."
        case .tooManyRequests: return "Too many attempts. Wait before trying again."
        case .accountExistsWithDifferentCredential:
            return "An account already exists with this email using a different sign-in method."
        default:
            let desc = error.localizedDescription
            if desc.lowercased().contains("client id") || desc.lowercased().contains("client_id") {
                return "Google Sign-In is misconfigured (client ID mismatch). Reinstall the latest build."
            }
            return desc
        }
    }
}
