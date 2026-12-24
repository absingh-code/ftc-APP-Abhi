import Foundation

/// Team role rules shared by the app. Keep these lists aligned with `writer`,
/// `coordinator`, `invitationRole`, `validApprover` and the administrator
/// promotion rule in `firebase/firestore.rules`.
///
/// - Administrator: manages the team, promotes teammates and hands off ownership.
/// - Mentor and Coach: coordinators. Finance, procurement, invites and moderation.
/// - Member: edits team records, chat and checklists.
/// - Scout: records scouting observations and edits team records.
/// - Viewer: reads the workspace and chat, cannot edit records.
enum TeamRoles {
    static let administrators: Set<String> = ["admin"]
    static let coordinators: Set<String> = ["admin", "mentor", "coach"]
    static let writers: Set<String> = ["admin", "mentor", "coach", "member", "scout"]
    /// Roles a coordinator can invite and an administrator can promote.
    static let invitable: Set<String> = ["mentor", "coach", "member", "scout", "viewer"]

    static func canEdit(_ role: String) -> Bool { role != "viewer" }

    static func canCoordinate(_ role: String) -> Bool { coordinators.contains(role) }

    static func isAdministrator(_ role: String) -> Bool { administrators.contains(role) }

    /// Full role name for rosters, badges and settings. Shown on one line.
    static func title(_ role: String) -> String {
        switch role {
        case "admin": return "Administrator"
        case "mentor": return "Mentor"
        case "coach": return "Coach"
        case "member": return "Member"
        case "scout": return "Scout"
        case "viewer": return "Viewer"
        default: return role.capitalized
        }
    }
}

/// One selectable role in the invite sheet. The list layout keeps every role
/// name on a single normal line, even with five options and large text.
struct InviteRoleOption: Identifiable {
    let role: String
    let title: String
    let detail: String
    let icon: String

    var id: String { role }
}

extension TeamRoles {
    static let inviteOptions: [InviteRoleOption] = [
        InviteRoleOption(role: "member", title: "Member",
                         detail: "Edit records, chat and run checklists.", icon: "person"),
        InviteRoleOption(role: "scout", title: "Scout",
                         detail: "Record match and pit observations and edit team records.", icon: "binoculars"),
        InviteRoleOption(role: "viewer", title: "Viewer",
                         detail: "Read the workspace and chat. Cannot edit records.", icon: "eye"),
        InviteRoleOption(role: "mentor", title: "Mentor",
                         detail: "Member tools plus finance, procurement, invites and moderation.", icon: "graduationcap"),
        InviteRoleOption(role: "coach", title: "Coach",
                         detail: "Team lead access to finance, procurement, invites and moderation.", icon: "flag"),
    ]
}
