import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import Foundation
import SwiftData
import XCTest
@testable import FTCTeamHub

final class NativeCollaborationTests: XCTestCase {
    private let emulatorHost = "127.0.0.1"

    @MainActor
    func testNativeClientsShareRecordsAndReplayDurableOutbox() async throws {
        try await requireEmulators()

        let sender = try await connect("native-sender")
        let scout = try await connect("native-scout")
        XCTAssertNotEqual(sender.uid, scout.uid)
        let access = TeamAccess(id: "native-fixture", name: "Wild Circuits simulator", number: 36611, role: "member")
        let first = try SharedWorkspace(db: sender.db, team: access, uid: sender.uid)
        let second = try SharedWorkspace(db: scout.db, team: access, uid: scout.uid)
        defer { first.stop(); second.stop() }
        second.openChat()
        // Confirm the seeded memberships using the same authenticated native clients.
        for client in [sender, scout] {
            let membership = try await seededMembership(for: client, access: access)
            XCTAssertEqual(membership.get("active") as? Bool, true, "Native fixture membership is missing or inactive: \(client.uid)")
        }
        try await until("Both workspaces loaded and the chat listener was ready", timeout: 45, diagnostics: {
            "first.recordsReady=\(first.recordsReady), second.recordsReady=\(second.recordsReady), second.messagesReady=\(second.messagesReady)"
        }) {
            first.recordsReady && second.recordsReady && second.messagesReady
        }

        let message = "Native test " + UUID().uuidString
        try first.enqueueMessage(message)
        try await until("Teammate received an acknowledged chat message") {
            second.messages.contains { $0.text == message && $0.sender == sender.uid && $0.delivery == .sent }
        }

        let task = TaskItem(title: "Native task " + UUID().uuidString, assignedToID: scout.uid)
        let taskID = task.id
        first.container.mainContext.insert(task)
        try first.save(first.container.mainContext)
        try await until("Teammate received the task") { try self.task(taskID, in: second)?.status == "todo" }

        try await scout.db.disableNetwork()
        try await until("Second device reported its offline state") { !second.online }
        let assigned = try XCTUnwrap(self.task(taskID, in: second))
        assigned.status = "done"
        try second.save(second.container.mainContext)
        XCTAssertTrue(second.pending.contains { $0.record?.key == taskID.uuidString })
        second.stop()

        let reopened = try SharedWorkspace(db: scout.db, team: access, uid: scout.uid)
        defer { reopened.stop() }
        XCTAssertTrue(reopened.pending.contains { $0.record?.key == taskID.uuidString })
        try await scout.db.enableNetwork()
        try await until("First device received the second device's restored update") {
            try self.task(taskID, in: first)?.status == "done" && reopened.pending.isEmpty
        }
    }

    @MainActor
    func testCoordinatorRemovesReportedChatMessage() async throws {
        try await requireEmulators()

        let sender = try await connect("native-sender")
        let reporter = try await connect("native-scout")
        let lead = try await connect("native-lead")
        let memberAccess = TeamAccess(id: "native-fixture", name: "Wild Circuits simulator", number: 36611, role: "member")
        let leadAccess = TeamAccess(id: "native-fixture", name: "Wild Circuits simulator", number: 36611, role: "admin")
        let senderSpace = try SharedWorkspace(db: sender.db, team: memberAccess, uid: sender.uid)
        let reporterSpace = try SharedWorkspace(db: reporter.db, team: memberAccess, uid: reporter.uid)
        let leadSpace = try SharedWorkspace(db: lead.db, team: leadAccess, uid: lead.uid)
        defer { senderSpace.stop(); reporterSpace.stop(); leadSpace.stop() }
        for client in [sender, reporter, lead] {
            let membership = try await seededMembership(for: client, access: memberAccess)
            XCTAssertEqual(membership.get("active") as? Bool, true,
                           "Native fixture membership is missing or inactive: \(client.uid)")
        }
        senderSpace.openChat()
        reporterSpace.openChat()
        leadSpace.openChat()
        try await until("All workspace and chat listeners were ready", timeout: 45, diagnostics: {
            "sender=\(senderSpace.recordsReady)/\(senderSpace.messagesReady) reporter=\(reporterSpace.recordsReady)/\(reporterSpace.messagesReady) lead=\(leadSpace.recordsReady)/\(leadSpace.messagesReady)"
        }) {
            senderSpace.recordsReady && senderSpace.messagesReady
                && reporterSpace.recordsReady && reporterSpace.messagesReady
                && leadSpace.recordsReady && leadSpace.messagesReady
        }

        let text = "Moderation fixture " + UUID().uuidString
        try senderSpace.enqueueMessage(text)
        try await until("Reporter received the chat message") {
            reporterSpace.messages.contains { $0.text == text && $0.sender == sender.uid && $0.delivery == .sent }
        }
        let message = try XCTUnwrap(reporterSpace.messages.first { $0.text == text })
        try await reporterSpace.report(message, reason: .other)

        var open: [WorkspaceMessageReport] = []
        let reportDeadline = Date.now.addingTimeInterval(20)
        repeat {
            open = try await leadSpace.pendingMessageReports()
            if open.contains(where: { $0.messageID == message.id }) { break }
            try await Task.sleep(for: .milliseconds(250))
        } while Date.now < reportDeadline
        let report = try XCTUnwrap(open.first { $0.messageID == message.id }, "Lead did not receive the open report")
        let reportedText = try await leadSpace.reportedMessage(report)
        XCTAssertEqual(reportedText, text)

        try await leadSpace.removeReportedMessage(report, note: "Removed in native moderation test")
        try await until("Moderated message disappeared from the reporter chat", timeout: 20) {
            !reporterSpace.messages.contains { $0.id == message.id }
        }
        var remaining: [WorkspaceMessageReport] = []
        let reviewDeadline = Date.now.addingTimeInterval(20)
        repeat {
            remaining = try await leadSpace.pendingMessageReports()
            if !remaining.contains(where: { $0.messageID == message.id }) { break }
            try await Task.sleep(for: .milliseconds(250))
        } while Date.now < reviewDeadline
        XCTAssertFalse(remaining.contains { $0.messageID == message.id },
                       "Open reports for the removed message were not marked reviewed")
    }

    @MainActor
    private func requireEmulators() async throws {
        guard await waitForEmulator(URL(string: "http://\(emulatorHost):9099/")!,
                                    label: "Auth", requiresEmulatorText: true) else {
            throw XCTSkip("Firebase Authentication emulator unavailable at \(emulatorHost):9099")
        }
        guard await waitForEmulator(URL(string: "http://\(emulatorHost):8080/")!,
                                    label: "Firestore", requiresEmulatorText: false) else {
            throw XCTSkip("Cloud Firestore emulator unavailable at \(emulatorHost):8080")
        }
    }

    @MainActor
    private func waitForEmulator(_ url: URL, label: String, requiresEmulatorText: Bool) async -> Bool {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 12
        configuration.timeoutIntervalForResource = 15
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        for attempt in 1...5 {
            do {
                let (body, response) = try await session.data(from: url)
                let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                if (200..<500).contains(status),
                   !requiresEmulatorText || String(decoding: body, as: UTF8.self).localizedCaseInsensitiveContains("emulator") {
                    return true
                }
                print("\(label) emulator readiness attempt \(attempt): unexpected HTTP \(status)")
            } catch {
                print("\(label) emulator readiness attempt \(attempt): \(error.localizedDescription)")
            }
            if attempt < 5 { try? await Task.sleep(for: .seconds(2)) }
        }
        return false
    }

    @MainActor
    private func seededMembership(for client: (uid: String, db: Firestore), access: TeamAccess) async throws -> DocumentSnapshot {
        let reference = client.db.collection("workspaces").document(access.id)
            .collection("members").document(client.uid)
        var lastError: Error?
        for attempt in 1...10 {
            do {
                return try await reference.getDocument(source: .server)
            } catch {
                lastError = error
                print("Firestore membership read attempt \(attempt) failed: \(error.localizedDescription)")
                if attempt < 10 { try await Task.sleep(for: .seconds(3)) }
            }
        }
        throw lastError ?? ReadinessTimeout(details: "Firestore membership read failed for \(client.uid)")
    }

    @MainActor
    private func connect(_ name: String) async throws -> (uid: String, db: Firestore) {
        let options = FirebaseOptions(googleAppID: "1:1234567890:ios:0123456789abcdef", gcmSenderID: "1234567890")
        options.projectID = "demo-ftcteamhub"
        options.apiKey = "demo-emulator-key"
        let instance = name + "-" + UUID().uuidString
        FirebaseApp.configure(name: instance, options: options)
        let app = try XCTUnwrap(FirebaseApp.app(name: instance))
        let auth = Auth.auth(app: app)
        auth.useEmulator(withHost: emulatorHost, port: 9099)
        let claims = ["sub": name, "email": name + "@example.test", "email_verified": true, "name": name] as [String: Any]
        let token = String(decoding: try JSONSerialization.data(withJSONObject: claims), as: UTF8.self)
        let result = try await auth.signIn(with: GoogleAuthProvider.credential(withIDToken: token, accessToken: ""))
        XCTAssertTrue(result.user.isEmailVerified)
        let db = Firestore.firestore(app: app)
        let settings = FirestoreSettings()
        settings.host = "\(emulatorHost):8080"
        settings.isSSLEnabled = false
        settings.cacheSettings = MemoryCacheSettings()
        db.settings = settings
        return (result.user.uid, db)
    }

    @MainActor
    private func task(_ id: UUID, in workspace: SharedWorkspace) throws -> TaskItem? {
        try workspace.container.mainContext.fetch(FetchDescriptor<TaskItem>(predicate: #Predicate { $0.id == id })).first
    }

    private struct ReadinessTimeout: LocalizedError {
        let details: String
        var errorDescription: String? { details }
    }

    @MainActor
    private func until(_ description: String, timeout: TimeInterval = 16, diagnostics: () -> String = { "" }, _ condition: () throws -> Bool) async throws {
        let limit = Date.now.addingTimeInterval(timeout)
        repeat {
            if try condition() { return }
            try await Task.sleep(for: .milliseconds(100))
        } while Date.now < limit
        throw ReadinessTimeout(details: "\(description) timed out after \(timeout)s. \(diagnostics())")
    }
}
