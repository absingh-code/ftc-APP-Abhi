//
//  DataResetManager.swift
//  FTCTeamHub
//
//  Wipes local SwiftData records. Reached only through a hidden gesture
//  (see SecretResetTrigger) — never a plainly visible button —
//  specifically so it can't be tapped by accident in the pit.
//
//  NOTE: this clears the on-device database only. Firestore copies can
//  re-sync down after login. Clear cloud collections in Firebase Console
//  if you need a full cloud wipe too.
//

import Foundation
import SwiftData

enum DataResetManager {

    /// Deletes all season data. Does NOT touch AppUser unless includeRoster is true.
    /// Re-seeds the official season calendar after wipe.
    @MainActor
    static func wipeAllLocalData(context: ModelContext, includeRoster: Bool) throws {
        try deleteAll(TaskItem.self, in: context)
        try deleteAll(NotebookEntry.self, in: context)
        try deleteAll(TestRunRecord.self, in: context)
        try deleteAll(Idea.self, in: context)
        try deleteAll(ActivityEvent.self, in: context)
        try deleteAll(Battery.self, in: context)
        try deleteAll(ChecklistRun.self, in: context)
        try deleteAll(InventoryItem.self, in: context)
        try deleteAll(ScoutingReport.self, in: context)
        try deleteAll(Sponsor.self, in: context)
        try deleteAll(BudgetExpense.self, in: context)
        try deleteAll(TrackedTeam.self, in: context)
        try deleteAll(TeamCalendarEvent.self, in: context)

        if includeRoster {
            try deleteAll(AppUser.self, in: context)
        }

        try context.save()

        // Restore the fixed season schedule so the calendar is never empty.
        SeasonCalendarSeeder.seedIfNeeded(context: context)
    }

    private static func deleteAll<T: PersistentModel>(_ type: T.Type, in context: ModelContext) throws {
        let descriptor = FetchDescriptor<T>()
        let items = try context.fetch(descriptor)
        for item in items {
            context.delete(item)
        }
    }
}
