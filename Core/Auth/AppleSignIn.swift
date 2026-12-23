import AuthenticationServices
import CryptoKit
import Foundation
import SwiftData

/// Apple requires the nonce sent to Apple to be the SHA-256 hash of the raw
/// nonce that Firebase verifies. The raw value never leaves memory.
enum AppleNonce {
    private static let characters = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")

    static func random(length: Int = 32) -> String {
        var generator = SystemRandomNumberGenerator()
        return String((0..<max(16, length)).compactMap { _ in characters.randomElement(using: &generator) })
    }

    static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    static func displayName(from components: PersonNameComponents?) -> String? {
        guard let components else { return nil }
        let formatted = PersonNameComponentsFormatter().string(from: components).trimmed
        guard !formatted.isEmpty else { return nil }
        return String(formatted.prefix(120))
    }
}

enum AppleSignInError: LocalizedError {
    case cancelled
    case missingNonce
    case missingCredential
    case message(String)

    var errorDescription: String? {
        switch self {
        case .cancelled: "Sign in was canceled."
        case .missingNonce: "Apple sign-in could not be verified. Try again."
        case .missingCredential: "Apple did not return an identity token. Try again."
        case .message(let text): text
        }
    }
}

enum AccountReauthenticationMethod: String, CaseIterable, Identifiable {
    case apple = "apple.com"
    case google = "google.com"
    case password = "password"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .apple: "Sign in with Apple"
        case .google: "Google"
        case .password: "Email & Password"
        }
    }

    var systemImage: String {
        switch self {
        case .apple: "apple.logo"
        case .google: "g.circle"
        case .password: "envelope"
        }
    }
}

struct AccountDeletionWorkspace: Identifiable {
    let id: String
    let name: String
    let number: Int
    let role: String
    /// Other active members only; the deleting account is never included.
    let activeMembers: [AppUser]
    /// Active invitations, read only when this team would be left with no administrator.
    let pendingInvites: [String]

    var isAdministrator: Bool { role == "admin" }
    var otherAdministrators: [AppUser] { activeMembers.filter { $0.role == "admin" } }
    /// Roles the Firestore promotion rule accepts. Keep this list aligned with
    /// `administrator(team)` promotion in firestore.rules.
    var eligibleSuccessors: [AppUser] {
        activeMembers.filter { ["mentor", "member", "scout", "viewer"].contains($0.role) }
    }

    /// A sole administrator with teammates must hand the role to someone else
    /// before the account can be removed, or the team would be left unmanaged.
    var needsOwnershipHandoff: Bool {
        isAdministrator && otherAdministrators.isEmpty && !activeMembers.isEmpty
    }

    /// A sole administrator and sole member leaves an empty team. The team's
    /// shared records are retained, but the app warns before allowing deletion.
    var becomesUnaided: Bool {
        isAdministrator && activeMembers.isEmpty
    }
}

struct AccountDeletionPlan {
    let workspaces: [AccountDeletionWorkspace]
    /// Every membership index read by the preflight, including inactive or
    /// malformed memberships that do not produce a workspace row.
    let membershipIDs: [String]

    init(workspaces: [AccountDeletionWorkspace], membershipIDs: [String] = []) {
        self.workspaces = workspaces
        self.membershipIDs = membershipIDs
    }

    var handoffs: [AccountDeletionWorkspace] { workspaces.filter(\.needsOwnershipHandoff) }
}

enum AccountDeletionError: LocalizedError {
    case notConfigured
    case noAccount
    case reauthenticationRequired
    case ownershipHandoffRequired([String])
    case message(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            "Account deletion needs a build connected to Firebase."
        case .noAccount:
            "Sign in again before deleting this account."
        case .reauthenticationRequired:
            "For your security, confirm your sign-in method again before deleting the account."
        case .ownershipHandoffRequired(let names):
            "Choose an active teammate to become administrator of \(names.joined(separator: ", ")) before deleting this account."
        case .message(let text):
            text
        }
    }
}

/// Removes device-local workspace copies for the departing account. Firestore
/// records are team-owned and intentionally retained.
@MainActor
enum AccountLocalData {
    private struct PendingRemoval: Codable {
        let projectID: String
        let uid: String
        let legacyIDs: [String]
        let teamIDs: [String]
    }

    private static let pendingCleanupKey = "pendingAccountCleanup"

    /// Removes what can be attributed to the account. Returns false if any
    /// filesystem removal failed, so the caller can keep a retry journal.
    @discardableResult
    static func remove(projectID: String, uid: String, legacyIDs: [String] = [], teamIDs: [String]) -> Bool {
        let files = FileManager.default
        var removedEverything = true
        for teamID in teamIDs {
            do {
                let folder = try WorkspaceStore.sharedFolder(project: projectID, team: teamID, uid: uid)
                try files.removeItem(at: folder)
            } catch {
                removedEverything = false
            }
        }

        let accountIDs = Set([uid] + legacyIDs)
        if let support = try? files.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                        appropriateFor: nil, create: false) {
            let stores = support.appendingPathComponent("Workspaces", isDirectory: true)
            for accountID in accountIDs {
                let digest = SHA256.hash(data: Data(accountID.utf8)).map { String(format: "%02x", $0) }.joined()
                let store = stores.appendingPathComponent(digest + ".store")
                for suffix in ["", "-shm", "-wal"] {
                    let file = URL(fileURLWithPath: store.path + suffix)
                    if files.fileExists(atPath: file.path) {
                        do { try files.removeItem(at: file) } catch { removedEverything = false }
                    }
                }
            }
        } else {
            removedEverything = false
        }

        // The membership directory is separate from the per-team workspace folders.
        do {
            let folder = try WorkspaceStore.sharedFolder(project: projectID, team: "membership-directory:", uid: uid)
            let snapshot = folder.appendingPathComponent("memberships.json")
            if files.fileExists(atPath: snapshot.path) {
                try files.removeItem(at: snapshot)
            }
        } catch {
            removedEverything = false
        }

        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "last-team-" + uid)
        defaults.removeObject(forKey: "pending-invite-code")
        AIPrivacy.clear(uid: uid)
        for key in defaults.dictionaryRepresentation().keys where key.contains(uid) {
            if key.hasPrefix("season-") || key.hasPrefix("followed-events-") || key.hasPrefix("event-") {
                defaults.removeObject(forKey: key)
            }
        }
        if let owner = defaults.string(forKey: "legacyWorkspaceOwner"), accountIDs.contains(owner) {
            let legacy = ModelConfiguration(schema: WorkspaceStore.legacy, isStoredInMemoryOnly: false,
                                            cloudKitDatabase: .none)
            var removedLegacy = true
            for suffix in ["", "-shm", "-wal"] {
                let file = URL(fileURLWithPath: legacy.url.path + suffix)
                if files.fileExists(atPath: file.path) {
                    do { try files.removeItem(at: file) } catch {
                        removedLegacy = false
                        removedEverything = false
                    }
                }
            }
            // Keep the owner key when a file remains, so a retry can still attribute it.
            if removedLegacy { defaults.removeObject(forKey: "legacyWorkspaceOwner") }
        }
        return removedEverything
    }

    /// Records the intent before the Firebase user is deleted. A crash between
    /// deletion and local cleanup leaves a durable retry record. Returns false
    /// when the journal could not be encoded or flushed.
    @discardableResult
    static func scheduleRemoval(projectID: String, uid: String, legacyIDs: [String], teamIDs: [String]) -> Bool {
        var records = pendingRemovals()
        if let index = records.firstIndex(where: { $0.uid == uid && $0.projectID == projectID }) {
            // A retry can have a shorter current membership list. Keep the earlier
            // paths so a previously discovered folder is not orphaned.
            let old = records[index]
            records[index] = PendingRemoval(projectID: projectID, uid: uid,
                                            legacyIDs: Array(Set(old.legacyIDs + legacyIDs)),
                                            teamIDs: Array(Set(old.teamIDs + teamIDs)))
        } else {
            records.append(PendingRemoval(projectID: projectID, uid: uid, legacyIDs: legacyIDs, teamIDs: teamIDs))
        }
        return persist(records)
    }

    /// Retries every pending cleanup, keeping records that still fail.
    @discardableResult
    static func performScheduledRemovals() -> Bool {
        let records = pendingRemovals()
        guard !records.isEmpty else { return true }
        var remaining: [PendingRemoval] = []
        for record in records {
            if !remove(projectID: record.projectID, uid: record.uid,
                       legacyIDs: record.legacyIDs, teamIDs: record.teamIDs) {
                remaining.append(record)
            }
        }
        return remaining.isEmpty && persist(remaining)
    }

    private static func pendingRemovals() -> [PendingRemoval] {
        guard let data = UserDefaults.standard.data(forKey: pendingCleanupKey),
              let records = try? JSONDecoder().decode([PendingRemoval].self, from: data) else { return [] }
        return records
    }

    @discardableResult
    private static func persist(_ records: [PendingRemoval]) -> Bool {
        if records.isEmpty {
            UserDefaults.standard.removeObject(forKey: pendingCleanupKey)
        } else if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: pendingCleanupKey)
        } else {
            return false
        }
        // This journal protects deletion after the Firebase user is gone; flush it
        // before that irreversible step rather than leaving it to a later write.
        return UserDefaults.standard.synchronize()
    }
}
