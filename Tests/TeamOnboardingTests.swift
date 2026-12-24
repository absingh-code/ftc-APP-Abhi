import Foundation
import XCTest
@testable import FTCTeamHub

/// Direct tests for the client side of team creation and invitation acceptance.
/// A fake `TeamOnboardingBackend` replaces Firestore, so every assertion here
/// exercises `AuthenticationViewModel.createTeam` and `.acceptInvite` itself.
final class TeamOnboardingTests: XCTestCase {
    private let user = AppUser(id: "uid-1", name: "Taylor Rivera", email: "taylor@example.com", role: "")
    private let inviteKey = "ftc-team-abc|taylor@example.com"

    // MARK: - createTeam

    @MainActor
    func testCreateTeamValidatesInputBeforeAnyWrite() async {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)

        await assertWorkspaceError("Enter a team name up to 80 characters.") {
            try await auth.createTeam(name: "   ", number: "36611", code: "ftc-team-abc")
        }
        await assertWorkspaceError("Enter a team name up to 80 characters.") {
            try await auth.createTeam(name: String(repeating: "a", count: 81), number: "36611", code: "ftc-team-abc")
        }
        for number in ["0", "1000000", "36a11", "", "-5"] {
            await assertWorkspaceError("Enter an FTC team number from 1 to 999999.") {
                try await auth.createTeam(name: "Wild Circuits", number: number, code: "ftc-team-abc")
            }
        }
        for code in ["abc", "has space", "team_code", String(repeating: "a", count: 65)] {
            await assertWorkspaceError("Use a workspace code of 4 to 64 lowercase letters, numbers or hyphens.") {
                try await auth.createTeam(name: "Wild Circuits", number: "36611", code: code)
            }
        }
        XCTAssertTrue(fake.createCalls.isEmpty)
        XCTAssertEqual(fake.membershipLoads, 0)
        XCTAssertTrue(auth.teams.isEmpty)
        XCTAssertNil(auth.requestedTeamID)
    }

    @MainActor
    func testCreateTeamRequiresVerifiedSessionForTheSignedInUser() async {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)

        fake.isEmailVerified = false
        await assertWorkspaceError("Sign in with a verified email before creating a team.") {
            try await auth.createTeam(name: "Wild Circuits", number: "36611", code: "ftc-team-abc")
        }
        fake.isEmailVerified = true
        fake.signedInUserID = "someone-else"
        await assertWorkspaceError("Sign in with a verified email before creating a team.") {
            try await auth.createTeam(name: "Wild Circuits", number: "36611", code: "ftc-team-abc")
        }
        XCTAssertTrue(fake.createCalls.isEmpty)
        XCTAssertEqual(fake.membershipLoads, 0)
    }

    @MainActor
    func testCreateTeamWritesAdminMemberNormalizesInputAndOpensCreatedTeam() async throws {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)

        try await auth.createTeam(name: "  Wild Circuits  ", number: " 36611 ", code: "  FTC-Team-AbC  ")

        XCTAssertEqual(fake.createCalls, [FakeOnboardingBackend.CreateCall(
            code: "ftc-team-abc", name: "Wild Circuits", number: 36611, uid: "uid-1", memberName: "Taylor Rivera"
        )])
        XCTAssertEqual(fake.membershipLoads, 1)
        XCTAssertEqual(auth.teams, [TeamAccess(id: "ftc-team-abc", name: "Wild Circuits", number: 36611, role: "admin")])
        XCTAssertEqual(auth.requestedTeamID, "ftc-team-abc")
        XCTAssertNil(auth.membershipError)
    }

    @MainActor
    func testCreateTeamAcceptsAnEightyScalarName() async throws {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)
        let name = String(repeating: "a", count: 80)

        try await auth.createTeam(name: name, number: "36611", code: "ftc-team-abc")

        XCTAssertEqual(fake.createCalls.first?.name, name)
        XCTAssertEqual(auth.teams.first?.role, "admin")
    }

    @MainActor
    func testCreateTeamMapsConnectivityDuplicateAndGenericFailures() async {
        let offline = NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet)
        let firestoreOffline = NSError(domain: "FIRFirestoreErrorDomain", code: 14)
        let duplicateCode = NSError(domain: "FIRFirestoreErrorDomain", code: 7)
        let other = NSError(domain: "FIRFirestoreErrorDomain", code: 13)
        let cases: [(Error, String)] = [
            (offline, "Couldn’t reach the team service. Check your connection and try again."),
            (firestoreOffline, "Couldn’t reach the team service. Check your connection and try again."),
            (duplicateCode, "Couldn’t create the team. Choose a different workspace code and try again."),
            (other, "Couldn’t create the team. Try again."),
        ]

        for (error, message) in cases {
            let fake = FakeOnboardingBackend()
            fake.createError = error
            let auth = makeModel(fake)
            await assertWorkspaceError(message) {
                try await auth.createTeam(name: "Wild Circuits", number: "36611", code: "ftc-team-abc")
            }
            XCTAssertTrue(fake.createCalls.isEmpty)
            XCTAssertEqual(fake.membershipLoads, 0)
            XCTAssertTrue(auth.teams.isEmpty)
            XCTAssertNil(auth.requestedTeamID)
            XCTAssertNil(auth.membershipError)
        }
    }

    // MARK: - acceptInvite

    @MainActor
    func testAcceptInviteRejectsMissingInactiveAndPrivilegedInvitesWithoutWriting() async {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)

        await assertWorkspaceError("There’s no active invitation for this email and workspace code.") {
            try await auth.acceptInvite("ftc-team-abc")
        }
        fake.invites[inviteKey] = OnboardingInvite(role: "member", active: false)
        await assertWorkspaceError("There’s no active invitation for this email and workspace code.") {
            try await auth.acceptInvite("ftc-team-abc")
        }
        for role in ["admin", "owner", ""] {
            fake.invites[inviteKey] = OnboardingInvite(role: role, active: true)
            await assertWorkspaceError("This invitation isn’t valid. Ask an administrator to send a new one.") {
                try await auth.acceptInvite("ftc-team-abc")
            }
        }
        fake.invites[inviteKey] = OnboardingInvite(role: nil, active: true)
        await assertWorkspaceError("This invitation isn’t valid. Ask an administrator to send a new one.") {
            try await auth.acceptInvite("ftc-team-abc")
        }
        for code in ["", "bad code", "abc"] {
            await assertWorkspaceError("Enter the workspace code for your verified email.") {
                try await auth.acceptInvite(code)
            }
        }
        XCTAssertTrue(fake.joinCalls.isEmpty)
        XCTAssertEqual(fake.memberLoads, 0, "An invalid invitation must be rejected before reading the member record")
        XCTAssertEqual(fake.membershipLoads, 0)
        XCTAssertTrue(auth.teams.isEmpty)
        XCTAssertNil(auth.requestedTeamID)
    }

    @MainActor
    func testAcceptInviteRequiresVerifiedEmailAndUsableAddress() async {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)
        fake.invites[inviteKey] = OnboardingInvite(role: "member", active: true)

        fake.isEmailVerified = false
        await assertWorkspaceError("Enter the workspace code for your verified email.") {
            try await auth.acceptInvite("ftc-team-abc")
        }
        fake.isEmailVerified = true
        fake.signedInUserID = "someone-else"
        await assertWorkspaceError("Enter the workspace code for your verified email.") {
            try await auth.acceptInvite("ftc-team-abc")
        }

        let noEmail = AuthenticationViewModel()
        noEmail.installOnboardingForTesting(
            user: AppUser(id: "uid-1", name: "Taylor Rivera", email: "", role: ""), service: fake
        )
        await assertWorkspaceError("Enter the workspace code for your verified email.") {
            try await noEmail.acceptInvite("ftc-team-abc")
        }
        XCTAssertEqual(fake.inviteLoads, 0)
        XCTAssertTrue(fake.joinCalls.isEmpty)
    }

    @MainActor
    func testAcceptInviteJoinsWithInviteRoleConsumesInviteAndOpensJoinedTeam() async throws {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)
        fake.directory = [TeamAccess(id: "older-team", name: "Older Team", number: 100, role: "admin")]
        fake.invites[inviteKey] = OnboardingInvite(role: "scout", active: true)

        try await auth.acceptInvite("  FTC-Team-ABC ")

        XCTAssertEqual(fake.joinCalls, [FakeOnboardingBackend.JoinCall(
            code: "ftc-team-abc", email: "taylor@example.com", uid: "uid-1", name: "Taylor Rivera", role: "scout"
        )])
        XCTAssertEqual(fake.invites[inviteKey], OnboardingInvite(role: "scout", active: false))
        XCTAssertEqual(fake.members["ftc-team-abc|uid-1"], OnboardingMember(active: true, role: "scout"))
        XCTAssertEqual(fake.membershipLoads, 1)
        XCTAssertEqual(auth.teams.map(\.id), ["older-team", "ftc-team-abc"])
        XCTAssertEqual(auth.teams.first { $0.id == "ftc-team-abc" }?.role, "scout")
        XCTAssertEqual(auth.requestedTeamID, "ftc-team-abc", "The joined team must open, not the older team")
        XCTAssertNil(auth.membershipError)
    }

    @MainActor
    func testAcceptInviteAcceptsMentorAndCoachInvitations() async throws {
        for role in ["mentor", "coach"] {
            let fake = FakeOnboardingBackend()
            let auth = makeModel(fake)
            fake.invites[inviteKey] = OnboardingInvite(role: role, active: true)

            try await auth.acceptInvite("ftc-team-abc")

            XCTAssertEqual(fake.joinCalls.map(\.role), [role])
            XCTAssertEqual(auth.teams.first?.role, role)
            XCTAssertTrue(TeamRoles.canCoordinate(role))
            XCTAssertTrue(TeamRoles.invitable.contains(role))
        }
    }

    @MainActor
    func testDisplayNamesUseEnteredNameOrEmailInsteadOfTeamMember() {
        XCTAssertEqual(AuthenticationViewModel.cleanedName("  Aabheer Singh  "), "Aabheer Singh")
        XCTAssertNil(AuthenticationViewModel.cleanedName("   "))
        XCTAssertEqual(AuthenticationViewModel.fallbackName(from: "taylor.rivera@example.com"), "Taylor Rivera")
        XCTAssertEqual(AuthenticationViewModel.fallbackName(from: "jordan_lee+robotics@example.com"), "Jordan Lee Robotics")
        XCTAssertEqual(AuthenticationViewModel.resolvedDisplayName(preferredName: "Aabheer Singh",
                                                                   accountName: "Team member",
                                                                   email: "a@example.com"), "Aabheer Singh")
        XCTAssertEqual(AuthenticationViewModel.resolvedDisplayName(preferredName: nil,
                                                                   accountName: "Team member",
                                                                   email: "alex.chen@example.com"), "Alex Chen")
        XCTAssertEqual(AuthenticationViewModel.resolvedDisplayName(preferredName: nil,
                                                                   accountName: nil,
                                                                   email: "taylor@example.com"), "Taylor")
    }

    @MainActor
    func testAcceptInviteKeepsAnActiveMembersRoleAndDoesNotWrite() async throws {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)
        fake.directory = [TeamAccess(id: "ftc-team-abc", name: "Wild Circuits", number: 36611, role: "mentor")]
        fake.members["ftc-team-abc|uid-1"] = OnboardingMember(active: true, role: "mentor")
        fake.invites[inviteKey] = OnboardingInvite(role: "viewer", active: true)

        try await auth.acceptInvite("ftc-team-abc")

        XCTAssertTrue(fake.joinCalls.isEmpty, "An active member must not overwrite the member record or role")
        XCTAssertEqual(fake.members["ftc-team-abc|uid-1"], OnboardingMember(active: true, role: "mentor"))
        XCTAssertEqual(fake.invites[inviteKey], OnboardingInvite(role: "viewer", active: true))
        XCTAssertEqual(fake.membershipLoads, 1)
        XCTAssertEqual(auth.teams.first?.role, "mentor")
        XCTAssertEqual(auth.requestedTeamID, "ftc-team-abc")
        XCTAssertNil(auth.membershipError)
    }

    @MainActor
    func testAcceptInviteRejoinsInactiveMemberWithInvitationRole() async throws {
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)
        fake.members["ftc-team-abc|uid-1"] = OnboardingMember(active: false, role: "admin")
        fake.invites[inviteKey] = OnboardingInvite(role: "member", active: true)

        try await auth.acceptInvite("ftc-team-abc")

        XCTAssertEqual(fake.joinCalls.map(\.role), ["member"], "A returning member gets the new invitation role, not the old one")
        XCTAssertEqual(fake.members["ftc-team-abc|uid-1"], OnboardingMember(active: true, role: "member"))
        XCTAssertEqual(auth.teams.first?.role, "member")
        XCTAssertEqual(auth.requestedTeamID, "ftc-team-abc")
    }

    @MainActor
    func testAcceptInviteMapsExpiredPermissionConnectivityAndGenericFailures() async {
        let offline = NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet)
        let permissionDenied = NSError(domain: "FIRFirestoreErrorDomain", code: 7)
        let firestoreOffline = NSError(domain: "FIRFirestoreErrorDomain", code: 14)
        let other = NSError(domain: "FIRFirestoreErrorDomain", code: 13)
        let connectivity = "Couldn’t reach the team service. Check your connection and try again."
        let expired = "Couldn’t accept this invitation. It may have expired or changed. Ask an administrator to resend it, then try again."

        let readCases: [(Error, String)] = [(permissionDenied, expired), (offline, connectivity), (other, "Couldn’t accept the invitation. Try again.")]
        for (error, message) in readCases {
            let fake = FakeOnboardingBackend()
            fake.inviteError = error
            let auth = makeModel(fake)
            await assertWorkspaceError(message) { try await auth.acceptInvite("ftc-team-abc") }
            XCTAssertTrue(fake.joinCalls.isEmpty)
            XCTAssertEqual(fake.membershipLoads, 0)
        }

        let writeCases: [(Error, String)] = [
            (permissionDenied, expired),
            (firestoreOffline, connectivity),
            (offline, connectivity),
            (other, "Couldn’t accept the invitation. Try again."),
        ]
        for (error, message) in writeCases {
            let fake = FakeOnboardingBackend()
            fake.invites[inviteKey] = OnboardingInvite(role: "member", active: true)
            fake.joinError = error
            let auth = makeModel(fake)
            await assertWorkspaceError(message) { try await auth.acceptInvite("ftc-team-abc") }
            XCTAssertFalse(fake.joinCalls.isEmpty)
            XCTAssertEqual(fake.membershipLoads, 0)
            XCTAssertNil(auth.requestedTeamID)
            XCTAssertEqual(fake.invites[inviteKey]?.active, true, "A failed join must leave the invitation active")
        }
    }

    @MainActor
    func testAcceptInviteReportsRefreshFailureAfterACommittedJoin() async throws {
        let fake = FakeOnboardingBackend()
        fake.invites[inviteKey] = OnboardingInvite(role: "member", active: true)
        fake.membershipsError = NSError(domain: "FIRFirestoreErrorDomain", code: 13)
        let auth = makeModel(fake)

        try await auth.acceptInvite("ftc-team-abc")

        XCTAssertEqual(fake.joinCalls.count, 1)
        XCTAssertNil(auth.requestedTeamID)
        XCTAssertEqual(auth.membershipError, "Couldn’t verify your team access. Connect to the internet and retry.")
    }

    // MARK: - Invite links

    @MainActor
    func testInviteLinksAreParsedAndPreservedUntilAccepted() async throws {
        defer { PendingInvite.clear() }
        PendingInvite.clear()

        XCTAssertEqual(AuthenticationViewModel.inviteCode(from: URL(string: "ftcteamhub://join?code=FTC-Team-ABC")!),
                       "ftc-team-abc")
        XCTAssertEqual(AuthenticationViewModel.inviteCode(from: URL(string: "ftcteamhub://join/ftc-team-xyz")!),
                       "ftc-team-xyz")
        XCTAssertNil(AuthenticationViewModel.inviteCode(from: URL(string: "https://example.com/join?code=ftc-team-abc")!))
        XCTAssertNil(AuthenticationViewModel.inviteCode(from: URL(string: "ftcteamhub://open?code=ftc-team-abc")!))
        XCTAssertNil(AuthenticationViewModel.inviteCode(from: URL(string: "ftcteamhub://join?code=bad")!))

        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)
        XCTAssertTrue(auth.handleInviteLink(URL(string: "ftcteamhub://join?code=FTC-Team-ABC")!))
        XCTAssertEqual(auth.pendingInviteCode, "ftc-team-abc")
        XCTAssertEqual(PendingInvite.load(), "ftc-team-abc")

        // A new view model simulates a relaunch: the code survives sign-in.
        let relaunched = makeModel(fake)
        XCTAssertEqual(relaunched.pendingInviteCode, "ftc-team-abc")
        fake.invites[inviteKey] = OnboardingInvite(role: "member", active: true)

        try await relaunched.acceptInvite(relaunched.pendingInviteCode ?? "")

        XCTAssertNil(relaunched.pendingInviteCode)
        XCTAssertNil(PendingInvite.load())
        XCTAssertEqual(fake.joinCalls.count, 1)
        XCTAssertEqual(relaunched.requestedTeamID, "ftc-team-abc")
    }

    @MainActor
    func testInviteLinkDoesNotReplaceACodeWhenTheLinkIsInvalid() {
        defer { PendingInvite.clear() }
        PendingInvite.clear()
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)

        XCTAssertFalse(auth.handleInviteLink(URL(string: "ftcteamhub://join?code=x")!))
        XCTAssertNil(auth.pendingInviteCode)
        XCTAssertNil(PendingInvite.load())
    }

    @MainActor
    func testCreatingATeamClearsAPendingInvite() async throws {
        defer { PendingInvite.clear() }
        PendingInvite.clear()
        let fake = FakeOnboardingBackend()
        let auth = makeModel(fake)
        auth.handleInviteLink(URL(string: "ftcteamhub://join?code=ftc-team-abc")!)

        try await auth.createTeam(name: "Wild Circuits", number: "36611", code: "ftc-new-team")

        XCTAssertNil(auth.pendingInviteCode)
        XCTAssertNil(PendingInvite.load())
        XCTAssertEqual(auth.requestedTeamID, "ftc-new-team")
    }

    // MARK: - Helpers

    @MainActor
    private func makeModel(_ fake: FakeOnboardingBackend) -> AuthenticationViewModel {
        fake.signedInUserID = user.id
        let model = AuthenticationViewModel()
        model.installOnboardingForTesting(user: user, service: fake)
        return model
    }

    @MainActor
    private func assertWorkspaceError(_ expected: String, file: StaticString = #filePath, line: UInt = #line,
                                      _ operation: () async throws -> Void) async {
        do {
            try await operation()
            XCTFail("Expected error: \(expected)", file: file, line: line)
        } catch {
            XCTAssertEqual(error.localizedDescription, expected, file: file, line: line)
        }
    }
}

@MainActor
private final class FakeOnboardingBackend: TeamOnboardingBackend {
    struct CreateCall: Equatable {
        let code: String
        let name: String
        let number: Int
        let uid: String
        let memberName: String
    }

    struct JoinCall: Equatable {
        let code: String
        let email: String
        let uid: String
        let name: String
        let role: String
    }

    var signedInUserID: String?
    var isEmailVerified = true

    private(set) var createCalls: [CreateCall] = []
    private(set) var joinCalls: [JoinCall] = []
    private(set) var membershipLoads = 0
    private(set) var inviteLoads = 0
    private(set) var memberLoads = 0

    var createError: Error?
    var inviteError: Error?
    var memberError: Error?
    var joinError: Error?
    var membershipsError: Error?

    var directory: [TeamAccess] = []
    var invites: [String: OnboardingInvite] = [:]
    var members: [String: OnboardingMember] = [:]

    func createWorkspace(code: String, name: String, number: Int, uid: String, memberName: String) async throws {
        if let createError { throw createError }
        createCalls.append(CreateCall(code: code, name: name, number: number, uid: uid, memberName: memberName))
        members[key(code, uid)] = OnboardingMember(active: true, role: "admin")
        directory.removeAll { $0.id == code }
        directory.append(TeamAccess(id: code, name: name, number: number, role: "admin"))
    }

    func loadInvite(code: String, email: String) async throws -> OnboardingInvite? {
        inviteLoads += 1
        if let inviteError { throw inviteError }
        return invites[key(code, email)]
    }

    func loadMember(code: String, uid: String) async throws -> OnboardingMember? {
        memberLoads += 1
        if let memberError { throw memberError }
        return members[key(code, uid)]
    }

    func joinWorkspace(code: String, email: String, uid: String, name: String, role: String) async throws {
        joinCalls.append(JoinCall(code: code, email: email, uid: uid, name: name, role: role))
        if let joinError { throw joinError }
        members[key(code, uid)] = OnboardingMember(active: true, role: role)
        if let invite = invites[key(code, email)] {
            invites[key(code, email)] = OnboardingInvite(role: invite.role, active: false)
        }
        directory.removeAll { $0.id == code }
        directory.append(TeamAccess(id: code, name: "Joined " + code, number: 36611, role: role))
    }

    func loadMemberships(uid: String) async throws -> [TeamAccess] {
        membershipLoads += 1
        if let membershipsError { throw membershipsError }
        return directory
    }

    private func key(_ code: String, _ value: String) -> String { code + "|" + value }
}
