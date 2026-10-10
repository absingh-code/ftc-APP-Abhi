import Foundation
import SwiftData
import FirebaseFirestore

extension FirebaseSyncService {

    /// Call from `start` after other listeners are attached (see note in start wiring).
    func startSeasonEventSync() {
        listenForSeasonEventChanges()
        seedSeasonEventsToCloudIfNeeded()
    }

    func stopSeasonEventSync() {
        // Listener is stored on the service via associated approach: use shared holder.
        SeasonEventSyncState.shared.listener?.remove()
        SeasonEventSyncState.shared.listener = nil
    }

    func pushSeasonEvent(_ event: TeamCalendarEvent) {
        let data: [String: Any] = [
            "title": event.title,
            "venue": event.venue,
            "address": event.address,
            "startDate": event.startDate,
            "endDate": event.endDate,
            "notes": event.notes,
            "isChampionship": event.isChampionship,
            "sortOrder": event.sortOrder
        ]
        Firestore.firestore().collection("seasonEvents").document(event.id.uuidString).setData(data, merge: true)
    }

    private func seedSeasonEventsToCloudIfNeeded() {
        guard let context = SeasonEventSyncState.shared.modelContext else { return }
        let descriptor = FetchDescriptor<TeamCalendarEvent>()
        guard let local = try? context.fetch(descriptor), !local.isEmpty else { return }
        for event in local {
            pushSeasonEvent(event)
        }
    }

    private func listenForSeasonEventChanges() {
        SeasonEventSyncState.shared.listener?.remove()
        SeasonEventSyncState.shared.listener = Firestore.firestore()
            .collection("seasonEvents")
            .order(by: "sortOrder")
            .addSnapshotListener { snapshot, error in
                guard let snapshot, error == nil else { return }
                Task { @MainActor in
                    for change in snapshot.documentChanges {
                        FirebaseSyncService.upsertSeasonEvent(from: change.document)
                    }
                }
            }
    }

    @MainActor
    private static func upsertSeasonEvent(from document: QueryDocumentSnapshot) {
        guard let context = SeasonEventSyncState.shared.modelContext,
              let id = UUID(uuidString: document.documentID) else { return }
        let data = document.data()
        let descriptor = FetchDescriptor<TeamCalendarEvent>(predicate: #Predicate { $0.id == id })
        let existing = try? context.fetch(descriptor).first
        let event = existing ?? TeamCalendarEvent(
            id: id,
            title: data["title"] as? String ?? "",
            venue: data["venue"] as? String ?? "",
            address: data["address"] as? String ?? "",
            startDate: (data["startDate"] as? Timestamp)?.dateValue() ?? .now,
            endDate: (data["endDate"] as? Timestamp)?.dateValue() ?? .now
        )
        event.title = data["title"] as? String ?? event.title
        event.venue = data["venue"] as? String ?? event.venue
        event.address = data["address"] as? String ?? event.address
        event.startDate = (data["startDate"] as? Timestamp)?.dateValue() ?? event.startDate
        event.endDate = (data["endDate"] as? Timestamp)?.dateValue() ?? event.endDate
        event.notes = data["notes"] as? String ?? event.notes
        event.isChampionship = data["isChampionship"] as? Bool ?? event.isChampionship
        event.sortOrder = data["sortOrder"] as? Int ?? event.sortOrder
        if existing == nil { context.insert(event) }
        try? context.save()
    }
}

/// Holds context + listener for season event sync without editing the large main sync file body.
@MainActor
enum SeasonEventSyncState {
    static let shared = Holder()
    final class Holder {
        var modelContext: ModelContext?
        var listener: ListenerRegistration?
    }
}
