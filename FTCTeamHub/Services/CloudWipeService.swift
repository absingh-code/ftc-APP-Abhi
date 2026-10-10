import Foundation
import FirebaseFirestore
import FirebaseAuth

/// Deletes every document in the app's synced Firestore collections
/// (except users/teamMembers — rules disallow client deletes there).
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
        "seasonEvents"
    ]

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
