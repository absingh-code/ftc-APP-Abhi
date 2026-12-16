import Foundation
import SwiftData

/// Small hooks so season event sync starts/stops with the main sync service.
extension FirebaseSyncService {

    /// Invoke at the end of `start(modelContext:)` — use swizzling-free call sites from ContentView if needed.
    func attachSeasonEventSync(modelContext: ModelContext) {
        SeasonEventSyncState.shared.modelContext = modelContext
        startSeasonEventSync()
    }

    func detachSeasonEventSync() {
        stopSeasonEventSync()
        SeasonEventSyncState.shared.modelContext = nil
    }
}
