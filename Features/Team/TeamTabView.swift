import SwiftUI
import UniformTypeIdentifiers

struct TeamTabView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.teamWorkspace) private var workspace
    @AppStorage("localAssistantEnabled") private var localAssistantEnabled = true
    @State private var showingInvite = false
    @State private var quickLog = false

    var body: some View {
        List {
            if let team = auth.team {
                Section {
                    hubMasthead(team)
                        .listRowInsets(EdgeInsets(top: 8, leading: DS.Spacing.xl, bottom: 8, trailing: DS.Spacing.xl))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                if workspace?.team.canCoordinate == true || fixtureCoordinator {
                    Section {
                        Button { showingInvite = true } label: {
                            Label("Invite a Teammate", systemImage: "person.badge.plus")
                        }
                        .buttonStyle(HubPrimaryAction())
                        .listRowInsets(EdgeInsets(top: 4, leading: DS.Spacing.xl, bottom: 4, trailing: DS.Spacing.xl))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
            }
            Section {
                NavigationLink { OperationsHubView() } label: {
                    Label("Operations Overview", systemImage: "chart.bar.doc.horizontal")
                }
                if workspace?.team.canCoordinate == true {
                    NavigationLink { FinanceOverviewView() } label: { Label("Finance & Budget", systemImage: "banknote") }
                    NavigationLink { ProcurementView() } label: { Label("Procurement", systemImage: "shippingbox") }
                }
                NavigationLink { PartPlanView() } label: { Label("Part Plan", systemImage: "square.stack.3d.up") }
                NavigationLink { MeetingsView() } label: { Label("Meetings & Minutes", systemImage: "person.3") }
            } header: {
                hubSectionHeader("Operations")
            }
            Section {
                Button { quickLog = true } label: {
                    Label("Engineering Quick Log", systemImage: "square.and.pencil")
                }
                .disabled(workspace?.team.canEdit == false)
                NavigationLink { RobotSystemsView() } label: { Label("Robot & CAD", systemImage: "cpu") }
                NavigationLink { EngineeringSprintView() } label: { Label("Engineering Sprint", systemImage: "rectangle.3.group") }
                NavigationLink { PitBatteryLogView() } label: { Label("Battery Log", systemImage: "battery.100percent") }
            } header: {
                hubSectionHeader("Competition & build")
            }
            Section {
                NavigationLink { WorkspaceSearchView() } label: { Label("Workspace Search", systemImage: "magnifyingglass") }
                NavigationLink { InventoryInsightsView() } label: { Label("Inventory Insights", systemImage: "chart.bar") }
                NavigationLink { TeamCalendarView() } label: { Label("Team Calendar", systemImage: "calendar") }
                NavigationLink(value: HubArea.work) { Label("Work", systemImage: "checklist") }
                NavigationLink(value: HubArea.pit) { Label("Pit", systemImage: "wrench.and.screwdriver") }
                NavigationLink { PracticeLabView() } label: { Label("Practice Lab", systemImage: "stopwatch") }
                if let workspace {
                    NavigationLink { FilmLibraryView(library: workspace.film) } label: { Label("Match Film", systemImage: "film") }
                    NavigationLink { ScrimmagesView(workspace: workspace) } label: { Label("Scrimmages", systemImage: "flag.2.crossed") }
                }
                if localAssistantEnabled {
                    NavigationLink { LocalAssistantView() } label: { Label("Local Assistant", systemImage: "text.bubble") }
                }
            } header: {
                hubSectionHeader("Team tools")
            }
            if let workspace {
                Section {
                    NavigationLink { TeamChatView(workspace: workspace) } label: {
                        Label("Team Chat", systemImage: "bubble.left.and.bubble.right")
                    }
                    NavigationLink { AnnouncementList(workspace: workspace) } label: {
                        Label("Announcements", systemImage: "megaphone")
                    }
                    if workspace.team.canCoordinate {
                        NavigationLink { MessageReportsView(workspace: workspace) } label: {
                            Label("Message Reports", systemImage: "flag")
                        }
                    }
                } header: {
                    hubSectionHeader("Communication")
                }
                Section {
                    NavigationLink { RosterView(workspace: workspace) } label: {
                        Label("Roster", systemImage: "person.2")
                    }
                    if workspace.team.canCoordinate {
                        NavigationLink { TeamPortabilityView(workspace: workspace) } label: {
                            Label("Team Handoff", systemImage: "calendar.badge.clock")
                        }
                    }
                    Button { auth.switchTeam() } label: {
                        Label("Switch or Join a Team", systemImage: "arrow.left.arrow.right")
                    }
                    NavigationLink { SyncStatusView(workspace: workspace) } label: {
                        LabeledContent("Workspace Sync", value: workspace.online ? "Connected" : "Offline")
                    }
                } header: {
                    hubSectionHeader("Membership")
                }
            }
            Section {
                NavigationLink { AccountSettingsView() } label: {
                    Label("Settings", systemImage: "gearshape")
                }
            } header: {
                hubSectionHeader("Account")
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(20)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 48)
        .background(DS.Color.background)
        .floatingTabBarClearance()
        .sheet(isPresented: $showingInvite) {
            if let workspace {
                InviteView(team: workspace.team, online: workspace.online) { email, role in
                    try await workspace.invite(email: email, role: role)
                }
            } else if fixtureCoordinator, let team = auth.team {
                InviteView(team: team, online: true) { _, _ in }
            }
        }
        .sheet(isPresented: $quickLog) { EngineeringQuickLogView() }
        .navigationTitle("Hub")
        .navigationBarTitleDisplayMode(.large)
    }

    #if DEBUG
    /// UI-test fixture: without a live workspace the preview user acts as the
    /// team's coordinator so the invite action and sheet can be exercised.
    private var fixtureCoordinator: Bool {
        ProcessInfo.processInfo.arguments.contains("--ui-testing-invite")
    }
    #else
    private var fixtureCoordinator: Bool { false }
    #endif

    private func hubSectionHeader(_ title: String) -> some View {
        ConsoleEyebrow(text: title)
            .padding(.top, DS.Spacing.sm)
            .textCase(nil)
    }

    private func hubMasthead(_ team: TeamAccess) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            HStack(alignment: .top, spacing: DS.Spacing.lg) {
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    HStack(spacing: DS.Spacing.sm) {
                        HubMarkView(size: 20)
                        ConsoleEyebrow(text: "FTC #\(team.number)")
                    }
                    Text(team.name)
                        .font(.system(.largeTitle, design: .default).weight(.bold))
                        .fontWidth(.compressed)
                        .tracking(-0.8)
                        .foregroundStyle(DS.Color.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.65)
                        .accessibilityAddTraits(.isHeader)
                    HStack(spacing: DS.Spacing.sm) {
                        ConsoleStatus(title: team.roleLabel, tone: DS.Color.mint)
                        if let workspace {
                            ConsoleStatus(title: workspace.online ? "Synced" : "Offline",
                                          tone: workspace.online ? DS.Color.muted : DS.Color.signal)
                        }
                    }
                }
                Spacer(minLength: 0)
                HubCopyPill(text: team.id, label: "Copy code")
            }
            HubHairline()
            HStack(spacing: DS.Spacing.md) {
                VStack(alignment: .leading, spacing: 2) {
                    ConsoleEyebrow(text: "Workspace code")
                    Text(team.id)
                        .font(.subheadline.monospaced())
                        .foregroundStyle(DS.Color.ink)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength: DS.Spacing.sm)
                Link(destination: AppLinks.firstTeamURL(team.number) ?? URL(string: "https://www.firstinspires.org")!) {
                    HStack(spacing: 4) {
                        Text("FIRST profile")
                        Image(systemName: "arrow.up.right").font(.caption2.weight(.bold)).accessibilityHidden(true)
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(DS.Color.accent)
                    .frame(minHeight: 44)
                }
            }
        }
        .padding(DS.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }
}

private struct RosterView: View {
    let workspace: SharedWorkspace
    @State private var search = ""
    @State private var selected: AppUser?
    @State private var failure: String?

    private var visible: [AppUser] {
        workspace.members.filter { search.trimmed.isEmpty || $0.name.localizedCaseInsensitiveContains(search.trimmed) }
    }

    var body: some View {
        List {
            if visible.isEmpty {
                ContentUnavailableView(search.isEmpty ? "No roster to show" : "No matching members", systemImage: "person.2")
            }
            ForEach(visible) { member in
                NavigationLink {
                    Form {
                        LabeledContent("Name", value: member.name)
                        LabeledContent("Role", value: TeamRoles.title(member.role))
                        if workspace.team.canCoordinate && member.id != workspace.uid && !TeamRoles.isAdministrator(member.role) {
                            Button("Revoke Access", role: .destructive) { selected = member }
                        }
                        if workspace.team.role == "admin" && member.id != workspace.uid
                            && TeamRoles.invitable.contains(member.role) {
                            Button("Make Administrator", systemImage: "key") { promote(member) }
                        }
                    }
                    .navigationTitle("Member")
                } label: {
                    HStack(spacing: DS.Spacing.md) {
                        InitialsBadge(name: member.name)
                        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                            Text(member.name).font(.headline)
                            Text(TeamRoles.title(member.role))
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, DS.Spacing.xs)
                }
            }
        }
        .navigationTitle("Roster")
        .searchable(text: $search, prompt: "Find a teammate")
        .alert("Revoke team access?", isPresented: Binding(get: { selected != nil }, set: { if !$0 { selected = nil } }),
               presenting: selected) { member in
            Button("Revoke Access", role: .destructive) {
                Task {
                    do { try await workspace.revoke(member) }
                    catch { failure = "Couldn’t revoke access. Try again." }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { member in
            Text("\(member.name) will lose access to this team’s workspace.")
        }
        .alert("Membership update failed", isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })) {
            Button("OK") { failure = nil }
        } message: { Text(failure ?? "") }
    }

    private func promote(_ member: AppUser) {
        Task {
            do { try await workspace.promote(member) }
            catch { failure = "Couldn’t promote this member. Try again." }
        }
    }
}

struct InitialsBadge: View {
    let name: String

    var body: some View {
        let initials = name.split(separator: " ").prefix(2).compactMap(\.first)
        Text(String(initials).uppercased())
            .font(.caption.weight(.bold))
            .frame(width: 38, height: 38)
            .foregroundStyle(DS.Color.ink)
            .background(DS.Color.raised, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
            }
            .accessibilityHidden(true)
    }
}

private struct InviteView: View {
    let team: TeamAccess
    let online: Bool
    let sendInvite: @MainActor (String, String) async throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var role = "member"
    @State private var saving = false
    @State private var invited = false
    @State private var failure: String?
    @FocusState private var emailFocused: Bool

    private var emailProblem: String? {
        let value = email.trimmed
        guard !value.isEmpty else { return nil }
        let valid = value.count <= 254
            && value.range(of: #"^[^@/\s]+@[^@/\s]+\.[^@/\s]+$"#, options: .regularExpression) != nil
        return valid ? nil : "Enter a valid email address."
    }

    private var canInvite: Bool {
        !email.trimmed.isEmpty && emailProblem == nil && TeamRoles.invitable.contains(role) && !saving && online
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Color.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: DS.Spacing.xl) {
                        if invited {
                            successCard
                        } else {
                            inviteForm
                        }
                    }
                    .padding(DS.Spacing.xl)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Invite Teammate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(invited ? "Done" : "Cancel") { dismiss() }
                }
            }
            .animation(.easeOut(duration: 0.2), value: invited)
            .onChange(of: email) { _, _ in failure = nil }
        }
    }

    private var inviteForm: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Add a teammate")
                    .font(.title2.weight(.bold))
                    .tracking(-0.6)
                    .foregroundStyle(DS.Color.ink)
                Text("Invite the email they use to sign in. Only that verified account can accept.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Email address")
                HubInputField(focused: emailFocused, invalid: emailProblem != nil || failure != nil) {
                    TextField("Teammate’s email address", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .focused($emailFocused)
                }
                FormSaveError(message: emailProblem ?? failure)
            }
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Role")
                VStack(spacing: 0) {
                    ForEach(Array(TeamRoles.inviteOptions.enumerated()), id: \.element.id) { index, option in
                        roleRow(option)
                        if index < TeamRoles.inviteOptions.count - 1 { HubHairline() }
                    }
                }
                .padding(.horizontal, DS.Spacing.md)
                .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                        .strokeBorder(DS.Color.hairline, lineWidth: 1)
                }
            }
            if !online {
                Label("Connect to the internet to create an invitation.", systemImage: "wifi.slash")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(DS.Color.signal)
            }
            Button {
                send()
            } label: {
                HStack(spacing: DS.Spacing.sm) {
                    if saving { ProgressView().tint(DS.Color.onAction) }
                    Text(saving ? "Saving" : "Create Invitation")
                }
            }
            .buttonStyle(HubPrimaryAction())
            .disabled(!canInvite)
            Label("Workspace code \(team.id)", systemImage: "number")
                .font(.footnote.monospaced())
                .foregroundStyle(DS.Color.muted)
        }
        .padding(DS.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }

    /// One role per row keeps every role name on a single normal line, even
    /// with five roles or large accessibility text.
    private func roleRow(_ option: InviteRoleOption) -> some View {
        let selected = role == option.role
        return Button {
            role = option.role
        } label: {
            HStack(alignment: .center, spacing: DS.Spacing.md) {
                Image(systemName: option.icon)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(selected ? DS.Color.accent : DS.Color.muted)
                    .frame(width: 22)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.title)
                        .font(.subheadline.weight(selected ? .semibold : .medium))
                        .foregroundStyle(DS.Color.ink)
                        .lineLimit(1)
                    Text(option.detail)
                        .font(.caption)
                        .foregroundStyle(DS.Color.muted)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: DS.Spacing.sm)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.body)
                    .foregroundStyle(selected ? DS.Color.accent : DS.Color.muted)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, DS.Spacing.sm)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(option.title): \(option.detail)")
        .accessibilityAddTraits(selected ? [.isSelected] : [])
        .accessibilityIdentifier("invite-role-\(option.role)")
    }

    private var successCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            HStack(spacing: DS.Spacing.md) {
                HubMarkView(size: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Invitation ready")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(DS.Color.ink)
                    Text("\(email.trimmed) · \(TeamRoles.title(role))")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                }
            }
            Text("Team Hub does not send email. Share this link or code with your teammate. They must sign in with a verified account using this exact email.")
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Workspace code")
                HStack(spacing: DS.Spacing.sm) {
                    Text(team.id)
                        .font(.headline.monospaced())
                        .foregroundStyle(DS.Color.ink)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.horizontal, DS.Spacing.lg)
                        .background(DS.Color.raised, in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
                    HubCopyPill(text: team.id, label: "Copy")
                }
            }
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Invite link")
                HStack(spacing: DS.Spacing.sm) {
                    Text(inviteLink)
                        .font(.footnote.monospaced())
                        .foregroundStyle(DS.Color.ink)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.horizontal, DS.Spacing.lg)
                        .background(DS.Color.raised, in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
                    HubCopyPill(text: inviteLink, label: "Copy link")
                }
            }
            ShareLink(item: shareText) {
                Label("Share Invite Link", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(HubSecondaryAction())
            Button("Done") { dismiss() }
                .buttonStyle(HubPrimaryAction())
        }
        .padding(DS.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }

    private var inviteLink: String {
        "ftcteamhub://join?code=\(team.id)"
    }

    private var shareText: String {
        """
        You are invited to \(team.name) on Team Hub.

        Sign in with \(email.trimmed), then open this link:
        \(inviteLink)

        Or open Team Access → Join a Team and enter workspace code \(team.id).
        """
    }

    private func send() {
        guard canInvite else { return }
        saving = true
        failure = nil
        Task {
            defer { saving = false }
            do {
                try await sendInvite(email, role)
                withAnimation(.easeOut(duration: 0.2)) { invited = true }
            } catch let error as WorkspaceError {
                failure = error.localizedDescription
            } catch {
                failure = "Couldn’t create the invitation. Check your connection."
            }
        }
    }
}

struct AccountSettingsView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @AppStorage("appearance") private var appearance = Appearance.dark.rawValue
    @AppStorage("accentChoice") private var accentChoice = AccentChoice.mono.rawValue
    @AppStorage("localAssistantEnabled") private var localAssistantEnabled = true
    @State private var signOut = false
    @State private var showingDeletion = false
    @State private var archive: LegacyArchive?
    @State private var exporting = false
    @State private var archiveStatus: String?

    private var styleSummary: String {
        let mode = Appearance(rawValue: appearance)?.rawValue ?? "Dark"
        let accent = (AccentChoice(rawValue: accentChoice) ?? .mono).title
        return "\(mode) · \(accent)"
    }

    var body: some View {
        List {
            Section {
                NavigationLink { AppearanceStudioView() } label: {
                    Label("Appearance", systemImage: "paintbrush")
                }
                LabeledContent("Current style", value: styleSummary)
                Toggle("Local Assistant", isOn: $localAssistantEnabled)
            } header: {
                ConsoleEyebrow(text: "Personalization").textCase(nil)
            } footer: {
                Text("Surface mode, accent color and clock format are saved on this device and apply instantly.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
            }
            if let user = auth.currentUser {
                Section {
                    LabeledContent("Name", value: user.name)
                    if !user.email.isEmpty { LabeledContent("Email", value: user.email) }
                    if let team = auth.team { LabeledContent("Team role", value: team.roleLabel) }
                } header: {
                    ConsoleEyebrow(text: "Account").textCase(nil)
                } footer: {
                    Text("We ask only for the email and display name needed to sign in and identify you to your team. We never ask for a phone number or birthday.")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                }
            }
            Section {
                let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
                let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
                LabeledContent("Version", value: "\(version) (\(build))")
                LegalDocumentRow(title: "Privacy Policy", systemImage: "hand.raised",
                                 document: LegalDocument.privacy, identifier: "settings-privacy-policy")
                LegalDocumentRow(title: "Terms of Use", systemImage: "doc.text",
                                 document: LegalDocument.terms, identifier: "settings-terms")
                LegalDocumentRow(title: "Support Guide", systemImage: "book",
                                 document: LegalDocument.support, identifier: "settings-support-guide")
                ContactSupportRow(title: "Support / Contact Us", systemImage: "questionmark.circle",
                                  subject: "Team Hub Support", identifier: "settings-support")
                ContactSupportRow(title: "Report an App Issue", systemImage: "exclamationmark.bubble",
                                  subject: "Team Hub App Issue", identifier: "settings-issue")
            } header: {
                ConsoleEyebrow(text: "Legal & Support").textCase(nil)
            } footer: {
                Text("Team Hub is 100% free. There are no subscriptions, in-app purchases, ads or tracking. We do not sell your data. Privacy Policy and Terms of Use open inside the app. Support and issue reports open Mail to \(AppLinks.CONTACT_EMAIL).")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
            }
            Section {
                NavigationLink { AboutTeamHubView() } label: {
                    Label("About Team Hub", systemImage: "info.circle")
                }
                .accessibilityIdentifier("settings-about")
                LabeledContent("Created by", value: "Aabheer Singh")
                LabeledContent("Team", value: "FTC 36611 · Wild Circuits")
            } header: {
                ConsoleEyebrow(text: "About").textCase(nil)
            } footer: {
                Text("Made and created by Aabheer Singh · © 2026 Aabheer Singh. All rights reserved.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .accessibilityIdentifier("settings-credit")
            }
            if let googleID = auth.previousGoogleID {
                Section {
                    Button {
                        do {
                            archive = try LegacyArchive.export(googleID: googleID)
                            exporting = archive != nil
                            archiveStatus = archive == nil ? "No previous workspace belongs to this Google account on this device." : nil
                        } catch {
                            archiveStatus = "Couldn’t open the previous workspace. Its records are still on this device."
                        }
                    } label: {
                        Label("Export Previous Workspace", systemImage: "square.and.arrow.up")
                    }
                    if let archiveStatus {
                        Text(archiveStatus).font(.footnote).foregroundStyle(DS.Color.muted)
                    }
                } header: {
                    ConsoleEyebrow(text: "Legacy records").textCase(nil)
                }
            }
            if let message = auth.membershipError {
                Section {
                    FormSaveError(message: message)
                        .listRowBackground(Color.clear)
                }
            }
            Section {
                if auth.canDeleteAccount {
                    Button("Delete Account", role: .destructive) { showingDeletion = true }
                }
                Button("Sign Out", role: .destructive) { signOut = true }
            } footer: {
                Text("Deleting your account permanently removes your sign-in, profile, memberships and device copies. Shared team records stay with your team.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(20)
        .scrollContentBackground(.hidden)
        .background(DS.Color.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .fileExporter(isPresented: $exporting, document: archive, contentType: .json,
                      defaultFilename: "Team-Hub-legacy-records") { result in
            if case .failure = result { archiveStatus = "Couldn’t export the previous workspace." }
            archive = nil
        }
        .confirmationDialog("Sign out?", isPresented: $signOut, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive, action: auth.signOut)
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showingDeletion) { NavigationStack { DeleteAccountView() } }
    }
}

struct SyncStatusView: View {
    let workspace: SharedWorkspace
    @State private var failure: String?
    @State private var discarding: PendingWorkspaceWrite?

    var body: some View {
        List {
            Section("Connection") {
                LabeledContent("Team connection", value: workspace.online ? "Connected" : "Offline")
                FormSaveError(message: workspace.syncError ?? failure)
                Button("Reconnect", action: workspace.reconnect)
            }
            Section("Outgoing changes") {
                if workspace.pending.isEmpty { Label("All changes sent", systemImage: "checkmark.circle") }
                ForEach(workspace.pending) { write in
                    VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                        Text(write.label).font(.headline)
                        Text(write.text ?? write.record?.key ?? "").lineLimit(2).font(.subheadline)
                        if let error = write.failure {
                            Text(error).font(.footnote).foregroundStyle(.secondary)
                            Button("Retry") { update { try workspace.retry(write) } }
                                .buttonStyle(.bordered)
                            Button("Discard Pending Edit", role: .destructive) { discarding = write }
                                .buttonStyle(.bordered)
                        } else {
                            Label("Waiting to sync", systemImage: "clock").font(.footnote)
                        }
                    }
                    .padding(.vertical, DS.Spacing.xs)
                }
            }
        }
        .navigationTitle("Workspace Sync")
        .confirmationDialog("Discard this pending change?", isPresented: Binding(
            get: { discarding != nil }, set: { if !$0 { discarding = nil } }), presenting: discarding) { item in
            Button("Discard", role: .destructive) { update { try workspace.discard(item) } }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("The workspace will show the server copy. Any later pending edits to the same record will also be removed.")
        }
    }

    private func update(_ operation: () throws -> Void) {
        do { try operation(); failure = nil }
        catch { failure = "Couldn’t update the saved queue." }
    }
}
