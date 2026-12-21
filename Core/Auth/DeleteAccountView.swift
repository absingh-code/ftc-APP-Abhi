import AuthenticationServices
import SwiftUI

struct DeleteAccountView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss

    @State private var plan: AccountDeletionPlan?
    @State private var loading = true
    @State private var loadError: String?
    @State private var successors: [String: String] = [:]
    @State private var method: AccountReauthenticationMethod?
    @State private var password = ""
    @State private var reauthenticated = false
    @State private var confirming = false
    @State private var typedConfirmation = ""
    @State private var working = false
    @State private var failure: String?

    var body: some View {
        Form {
            if loading {
                Section {
                    ProgressView("Reviewing your account")
                }
            } else if let loadError {
                Section {
                    FormSaveError(message: loadError)
                    Button("Try Again") { Task { await load() } }
                }
            } else if let plan {
                content(plan)
            }
        }
        .navigationTitle("Delete Account")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }.disabled(working)
            }
        }
        .interactiveDismissDisabled(working)
        .task {
            if plan == nil { await load() }
        }
        .onDisappear { auth.discardAppleReauthenticationCode() }
        .alert("Delete this account?", isPresented: $confirming) {
            Button("Delete Account", role: .destructive) { Task { await remove() } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently deletes your sign-in account. Team records you created stay with your team.")
        }
    }

    @ViewBuilder
    private func content(_ plan: AccountDeletionPlan) -> some View {
        Section {
            Label("This can’t be undone", systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
            Text("Deleting your account removes your sign-in, profile, team membership list, and device copies of team workspaces. Team records, chat, and reports you created stay with the team under its retention policy.")
                .font(.footnote)
        }

        if !plan.workspaces.isEmpty {
            Section("Your teams") {
                ForEach(plan.workspaces) { workspace in
                    VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                        Text(workspace.name).font(.headline)
                        Text(workspace.role == "admin" ? "Administrator" : workspace.role.capitalized)
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    if workspace.needsOwnershipHandoff {
                        if workspace.eligibleSuccessors.isEmpty {
                            Text("No active teammate has a role that can be promoted to administrator. Ask a team administrator to repair the roster before deleting this account.")
                                .font(.footnote).foregroundStyle(.orange)
                        } else {
                            Picker("New administrator", selection: successorBinding(workspace)) {
                                Text("Choose a teammate").tag("")
                                ForEach(workspace.eligibleSuccessors) { member in
                                    Text(member.name).tag(member.id)
                                }
                            }
                            Text("You’re the only administrator. Choose an active teammate to take over before this account can be deleted.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    } else if workspace.becomesUnaided {
                        Text("No other active member. This team will have no administrator after deletion; its shared records remain in Firebase under the team’s retention policy.")
                            .font(.footnote).foregroundStyle(.orange)
                        if !workspace.pendingInvites.isEmpty {
                            Text("\(workspace.pendingInvites.count) pending invitation\(workspace.pendingInvites.count == 1 ? "" : "s") will be canceled.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }

        if !plan.handoffs.isEmpty {
            Section("Ownership handoff") {
                Text("The administrator change and your departure are written together when you confirm. If that write fails, nothing changes.")
                    .font(.footnote)
            }
        }

        Section("Confirm your identity") {
            if auth.reauthenticationMethods.count > 1 {
                Picker("Sign-in method", selection: methodBinding) {
                    ForEach(auth.reauthenticationMethods) { item in
                        Label(item.title, systemImage: item.systemImage).tag(Optional(item))
                    }
                }
            }
            if auth.reauthenticationMethods.contains(.apple), method != .some(.apple) {
                Text("Confirm with Apple to revoke the app’s Apple access as part of deletion.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            switch method {
            case .some(.apple):
                SignInWithAppleButton(.continue) { request in
                    auth.prepareAppleRequest(request)
                } onCompletion: { result in
                    Task { await verifyApple(result) }
                }
                .signInWithAppleButtonStyle(.white)
                .frame(minHeight: DS.Control.minimum)
                .accessibilityIdentifier("apple-reauthenticate")
            case .some(.google):
                Button {
                    Task { await verifyGoogle() }
                } label: {
                    HStack(spacing: DS.Spacing.sm) {
                        GoogleGlyph()
                            .frame(width: 18, height: 18)
                            .accessibilityHidden(true)
                        Text("Sign in with Google")
                    }
                }
                .buttonStyle(HubSecondaryAction())
                .accessibilityIdentifier("google-reauthenticate")
                .disabled(working)
            case .some(.password):
                SecureField("Password", text: $password)
                    .textContentType(.password)
                    .submitLabel(.go)
                    .onSubmit { Task { await verifyPassword() } }
                Button("Verify Password") { Task { await verifyPassword() } }
                    .disabled(password.isEmpty || working)
            case .none:
                Text("Sign in again before deleting this account.")
                    .foregroundStyle(.secondary)
            }
            if reauthenticated {
                Label("Identity confirmed", systemImage: "checkmark.seal.fill")
                    .foregroundStyle(.green)
            }
            if working { ProgressView() }
            FormSaveError(message: failure)
            if failure != nil, !working {
                Button("Reload Plan") { Task { await load() } }
            }
        }

        Section("Type DELETE to confirm") {
            TextField("DELETE", text: $typedConfirmation)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .accessibilityIdentifier("delete-account-confirmation")
        }

        Section {
            Button("Delete Account Permanently", role: .destructive) { confirming = true }
                .disabled(!ready(plan) || working)
        } footer: {
            Text("You’ll be signed out when Firebase deletes the account. If Firebase rejects the final step after team access changes, you stay signed in without team access and the app explains how to retry. This action cannot be undone.")
        }
    }

    private var methodBinding: Binding<AccountReauthenticationMethod?> {
        Binding(get: { method }, set: { method = $0 })
    }

    private func successorBinding(_ workspace: AccountDeletionWorkspace) -> Binding<String> {
        Binding(
            get: { successors[workspace.id] ?? "" },
            set: { successors[workspace.id] = $0.isEmpty ? nil : $0 }
        )
    }

    private func ready(_ plan: AccountDeletionPlan) -> Bool {
        guard reauthenticated, typedConfirmation.uppercased() == "DELETE" else { return false }
        return plan.handoffs.allSatisfy { workspace in
            guard let choice = successors[workspace.id] else { return false }
            return workspace.eligibleSuccessors.contains { $0.id == choice }
        }
    }

    private func load() async {
        loading = true
        loadError = nil
        do {
            let loaded = try await auth.loadAccountDeletionPlan()
            plan = loaded
            successors = successors.filter { team, member in
                loaded.workspaces.contains { workspace in
                    workspace.id == team && workspace.eligibleSuccessors.contains { $0.id == member }
                }
            }
            if method == nil { method = auth.reauthenticationMethods.first }
        } catch {
            loadError = error.localizedDescription
        }
        loading = false
    }

    private func verifyPassword() async {
        await verify { try await auth.reauthenticateWithPassword(password) }
    }

    private func verifyGoogle() async {
        await verify { try await auth.reauthenticateWithGoogle() }
    }

    private func verifyApple(_ result: Result<ASAuthorization, Error>) async {
        await verify { try await auth.reauthenticateWithApple(result) }
    }

    private func verify(_ work: @escaping () async throws -> Void) async {
        guard !working else { return }
        working = true
        failure = nil
        // A new provider attempt invalidates any earlier confirmation, including
        // a prior Apple code that a fresh request has just replaced.
        reauthenticated = false
        defer { working = false }
        do {
            try await work()
            password = ""
            reauthenticated = true
        } catch AppleSignInError.cancelled {
            // Canceling the provider is not an error worth a banner.
        } catch {
            failure = error.localizedDescription
        }
    }

    private func remove() async {
        guard let plan, ready(plan), !working else { return }
        working = true
        failure = nil
        do {
            try await auth.deleteAccount(successorIDs: successors)
            dismiss()
        } catch {
            if let error = error as? AccountDeletionError {
                if case .reauthenticationRequired = error { reauthenticated = false }
                if case .ownershipHandoffRequired(_) = error { await load() }
            }
            failure = error.localizedDescription
        }
        working = false
    }
}
