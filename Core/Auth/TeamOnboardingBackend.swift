import FirebaseAuth
import FirebaseFirestore
import Foundation

/// What the onboarding flow needs to know about an invitation document.
struct OnboardingInvite: Equatable {
    let role: String?
    let active: Bool
}

/// What the onboarding flow needs to know about an existing member document.
struct OnboardingMember: Equatable {
    let active: Bool
    let role: String?
}

/// Narrow seam around the Firestore and Auth calls used by `createTeam` and
/// `acceptInvite`. The app always uses `FirestoreTeamOnboardingBackend`; unit
/// tests install a fake to call those methods directly without a network.
@MainActor
protocol TeamOnboardingBackend {
    var signedInUserID: String? { get }
    var isEmailVerified: Bool { get }
    func createWorkspace(code: String, name: String, number: Int, uid: String, memberName: String) async throws
    func loadInvite(code: String, email: String) async throws -> OnboardingInvite?
    func loadMember(code: String, uid: String) async throws -> OnboardingMember?
    func joinWorkspace(code: String, email: String, uid: String, name: String, role: String) async throws
    func loadMemberships(uid: String) async throws -> [TeamAccess]
}

/// Live Firestore implementation. Each method mirrors the read and write shape
/// that `createsWorkspace` and `acceptsInvite` in `firebase/firestore.rules`
/// require, including the single atomic batch for each write.
@MainActor
struct FirestoreTeamOnboardingBackend: TeamOnboardingBackend {
    let db: Firestore

    var signedInUserID: String? { Auth.auth().currentUser?.uid }
    var isEmailVerified: Bool { Auth.auth().currentUser?.isEmailVerified == true }

    func createWorkspace(code: String, name: String, number: Int, uid: String, memberName: String) async throws {
        let tenant = db.collection("workspaces").document(code)
        let batch = db.batch()
        batch.setData([
            "name": name, "number": number,
            "createdBy": uid, "createdAt": FieldValue.serverTimestamp()
        ], forDocument: tenant)
        batch.setData([
            "name": memberName, "role": "admin", "active": true,
            "joinedAt": FieldValue.serverTimestamp()
        ], forDocument: tenant.collection("members").document(uid))
        batch.setData(["joinedAt": FieldValue.serverTimestamp()],
                      forDocument: db.collection("workspaceUsers").document(uid)
                        .collection("memberships").document(code))
        try await batch.commit()
    }

    func loadInvite(code: String, email: String) async throws -> OnboardingInvite? {
        let snapshot = try await db.collection("workspaces").document(code)
            .collection("invites").document(email).getDocument(source: .server)
        guard snapshot.exists else { return nil }
        return OnboardingInvite(role: snapshot.get("role") as? String,
                                active: snapshot.get("active") as? Bool == true)
    }

    func loadMember(code: String, uid: String) async throws -> OnboardingMember? {
        let snapshot = try await db.collection("workspaces").document(code)
            .collection("members").document(uid).getDocument(source: .server)
        guard snapshot.exists else { return nil }
        return OnboardingMember(active: snapshot.get("active") as? Bool == true,
                                role: snapshot.get("role") as? String)
    }

    func joinWorkspace(code: String, email: String, uid: String, name: String, role: String) async throws {
        let tenant = db.collection("workspaces").document(code)
        let invitation = tenant.collection("invites").document(email)
        let member = tenant.collection("members").document(uid)
        let index = db.collection("workspaceUsers").document(uid)
            .collection("memberships").document(code)
        let batch = db.batch()
        batch.setData([
            "name": name, "role": role, "active": true,
            "joinedAt": FieldValue.serverTimestamp()
        ], forDocument: member)
        batch.setData(["joinedAt": FieldValue.serverTimestamp()], forDocument: index)
        batch.updateData(["active": false, "acceptedBy": uid], forDocument: invitation)
        try await batch.commit()
    }

    func loadMemberships(uid: String) async throws -> [TeamAccess] {
        let refs = try await db.collection("workspaceUsers").document(uid)
            .collection("memberships").getDocuments(source: .server).documents
        var result: [TeamAccess] = []
        for ref in refs {
            let tenant = db.collection("workspaces").document(ref.documentID)
            let member = try await tenant.collection("members").document(uid).getDocument(source: .server)
            guard let data = member.data(), data["active"] as? Bool == true,
                  let role = data["role"] as? String else { continue }
            let info = try await tenant.getDocument(source: .server)
            guard let name = info.get("name") as? String, let number = info.get("number") as? Int else { continue }
            result.append(TeamAccess(id: ref.documentID, name: name, number: number, role: role))
        }
        return result
    }
}
