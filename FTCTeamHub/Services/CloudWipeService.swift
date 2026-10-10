import Foundation
import FirebaseFirestore
import FirebaseAuth

/// Deletes every document in the app's synced Firestore collections.
/// Requires the user to be signed in and rules that allow write/delete for signed-in users.
@MainActor
enum CloudWipeService {

    static let collectionsToWipe = [
        "tasks",
        "activity",
        "notebook",
        "ideas",
        "testRuns",
        "batteries",
        "checklists",
        "inventory",
        "scoutingReports",
        "teamSettings",
        "sponsors",
        "expenses",
        "chat",
        "users",
        "teamMembers",
        "seasonEvents"
    ]

    /// Returns true if wipe finished (or nothing to do). Throws on hard failures.
    static func wipeAllTeamCollections() async throws {
        guard Auth.auth().currentUser != nil else {
            throw NSError(
                domain: "CloudWipe",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Sign in before wiping cloud data."]
            )
        }

        let db = Firestore.firestore()

        for name in collectionsToWipe {
            try await deleteAllDocuments(in: db.collection(name))
        }
    }

    private static func deleteAllDocuments(in collection: CollectionReference) async throws {
        // Page through all docs (Firestore batch limit 500).
        while true {
            let snapshot = try await collection.limit(to: 400).getDocuments()
            if snapshot.documents.isEmpty { return }

            let batch = collection.firestore.batch()
            for doc in snapshot.documents {
                batch.deleteDocument(doc.reference)
            }
            try await batch.commit()

            if snapshot.documents.count < 400 { return }
        }
    }
}
