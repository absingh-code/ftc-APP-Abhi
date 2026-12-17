import AuthenticationServices
import GoogleSignInSwift
import SwiftUI

// Clamp before converting to Int so invalid or extreme dates cannot trap.
enum VerificationCooldown {
    static func seconds(until date: Date, now: Date) -> Int {
        let interval = date.timeIntervalSince(now)
        guard interval.isFinite, interval > 0 else { return 0 }
        return Int(ceil(min(interval, 60)))
    }
}

struct AuthenticationView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var email = ""
    @State private var showingEmail = false
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 46

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: textSize.isAccessibilitySize ? DS.Spacing.lg : DS.Spacing.xxl) {
                if !textSize.isAccessibilitySize {
                    TeamIdentity(name: "FTC Team Hub", number: nil)
                }
                if let notice = auth.accountDeletionNotice {
                    VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                        Label("Account deleted", systemImage: "checkmark.circle.fill")
                            .font(.subheadline.weight(.semibold))
                        Text(notice).font(.footnote).foregroundStyle(DS.Color.detail)
                        Button("Dismiss") { auth.dismissAccountDeletionNotice() }
                            .font(.footnote.weight(.semibold))
                    }
                    .padding(DS.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row))
                }
                if let warning = auth.localCleanupWarning {
                    VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                        Label("Device cleanup needs attention", systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(.orange)
                        Text(warning).font(.footnote).foregroundStyle(DS.Color.detail)
                        Button("Dismiss") { auth.dismissLocalCleanupWarning() }
                            .font(.footnote.weight(.semibold))
                    }
                    .padding(DS.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row))
                }
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    Text("Team Hub")
                        .font(.system(size: textSize.isAccessibilitySize ? min(heroSize, 64) : heroSize, weight: .bold))
                        .tracking(textSize.isAccessibilitySize ? -0.8 : -1.8)
                        .accessibilityAddTraits(.isHeader)
                    Text("Your team, from practice to competition.")
                        .font(.body).foregroundStyle(DS.Color.detail)
                    if !textSize.isAccessibilitySize {
                        Label("Competition · Engineering", systemImage: "flag.checkered")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityHidden(true)
                    }
                }
                if auth.isEmailConfigured || auth.isGoogleConfigured || auth.isAppleConfigured {
                    VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                        if auth.isEmailConfigured {
                            Button { showingEmail = true } label: {
                                if textSize.isAccessibilitySize {
                                    Text("Email Sign-In").fixedSize(horizontal: false, vertical: true)
                                } else {
                                    Label("Continue with Email", systemImage: "envelope")
                                }
                            }
                            .buttonStyle(HubPrimaryAction())
                            .accessibilityLabel("Continue with Email")
                            .disabled(auth.isSigningIn)
                        }
                        if auth.isAppleConfigured {
                            SignInWithAppleButton(.signIn) { request in
                                auth.prepareAppleRequest(request)
                            } onCompletion: { result in
                                Task { await auth.signInWithApple(result) }
                            }
                            .signInWithAppleButtonStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: DS.Control.minimum)
                            .accessibilityIdentifier("apple-sign-in")
                            .disabled(auth.isSigningIn)
                        }
                        if auth.isGoogleConfigured {
                            GoogleSignInButton(scheme: .light, style: .wide, state: auth.isSigningIn ? .disabled : .normal) {
                                Task { await auth.signIn() }
                            }
                            .frame(minHeight: DS.Control.minimum)
                            .dynamicTypeSize(...DynamicTypeSize.xLarge)
                            .accessibilityIdentifier("google-sign-in")
                        }
                        if auth.isSigningIn { ProgressView("Signing in") }
                        if case .error(let message) = auth.authState { FormSaveError(message: message) }
                    }
                    Label("Private team workspaces · Create or join with a code", systemImage: "lock.shield")
                        .font(.footnote).foregroundStyle(.secondary)
                } else {
                    DataNotice(title: "Sign-in unavailable",
                               detail: "Contact your team administrator for a build connected to the team workspace.",
                               icon: "person.crop.circle.badge.exclamationmark", retry: nil)
                }
            }
            .frame(maxWidth: 400, alignment: .leading)
            .padding(textSize.isAccessibilitySize ? DS.Spacing.lg : DS.Spacing.xxl)
            .padding(.top, textSize.isAccessibilitySize ? DS.Spacing.xs : DS.Spacing.xxxl)
            .frame(maxWidth: .infinity)
        }
        .background(DS.Color.background)
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $showingEmail) { EmailAccountView(email: $email) }
    }
}

private struct EmailAccountView: View {
    enum Step { case signIn, create, reset }

    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @Binding var email: String
    @State private var password = ""
    @State private var step = Step.signIn
    @State private var working = false
    @State private var message: String?
    @State private var resetSent = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Email address", text: $email)
                        .textContentType(.emailAddress).keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    if step != .reset {
                        SecureField("Password", text: $password)
                            .textContentType(step == .create ? .newPassword : .password)
                            .submitLabel(.go).onSubmit(submit)
                    }
                    Button(title, action: submit).disabled(working || resetSent)
                    if working { ProgressView() }
                    FormSaveError(message: message)
                    if resetSent {
                        Text("If this address can receive a reset link, it will arrive by email.")
                            .foregroundStyle(.secondary)
                    }
                }
                Section {
                    if step == .signIn {
                        Button("Create an Account") { move(to: .create) }
                        Button("Forgot Password?") { move(to: .reset) }
                    } else {
                        Button("Back to Sign In") { move(to: .signIn) }
                    }
                }
                .disabled(working)
            }
            .scrollContentBackground(.hidden)
            .background(DS.Color.background)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.disabled(working) } }
            .interactiveDismissDisabled(working)
        }
    }

    private var title: String {
        switch step {
        case .signIn: "Sign In with Email"
        case .create: "Create Account"
        case .reset: "Send Reset Link"
        }
    }

    private func move(to destination: Step) {
        password = ""
        message = nil
        resetSent = false
        step = destination
    }

    private func submit() {
        guard !working, !resetSent else { return }
        working = true
        message = nil
        Task {
            defer { working = false }
            do {
                if step == .reset {
                    try await auth.sendPasswordReset(email: email)
                    resetSent = true
                } else {
                    try await auth.authenticate(email: email, password: password, create: step == .create)
                    password = ""
                    // Auth state owns navigation; do not dismiss an already removed presenter.
                }
            } catch {
                password = ""
                message = error.localizedDescription
            }
        }
    }
}

struct VerifyEmailView: View {
    let address: String
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.scenePhase) private var scenePhase
    @State private var working = false
    @State private var error: String?
    @State private var sent = false
    @State private var showingDeletion = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                TeamIdentity(name: "FTC Team Hub", number: nil)
                Text("Verify your email").font(DS.Font.display).accessibilityAddTraits(.isHeader)
                Image(systemName: "envelope.badge.shield.half.filled").font(.system(size: 44)).foregroundStyle(DS.Color.accent).accessibilityHidden(true)
                Text("Open the verification link for \(address), then return here. If the link has expired, request a new one.")
                    .foregroundStyle(DS.Color.detail)
                Button("I’ve Verified My Email") { check(showResult: true) }
                    .buttonStyle(HubPrimaryAction()).disabled(working)
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let wait = VerificationCooldown.seconds(until: auth.verificationResendAt, now: context.date)
                    Button(wait > 0 ? "Resend in \(wait)s" : "Send Verification Link") { resend() }
                        .disabled(working || wait > 0)
                }
                Button("Use a Different Email", action: auth.signOut).disabled(working)
                if auth.canDeleteAccount {
                    Button("Delete Account", role: .destructive) { showingDeletion = true }
                        .disabled(working)
                }
                if let warning = auth.localCleanupWarning {
                    VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                        Label("Device cleanup needs attention", systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(.orange)
                        Text(warning).font(.footnote).foregroundStyle(DS.Color.detail)
                        Button("Dismiss") { auth.dismissLocalCleanupWarning() }
                            .font(.footnote.weight(.semibold))
                    }
                }
                if working { ProgressView() }
                if sent { Text("Verification link sent.").foregroundStyle(.secondary) }
                FormSaveError(message: error)
            }
            .frame(maxWidth: 400, alignment: .leading)
            .padding(DS.Spacing.xxl)
            .frame(maxWidth: .infinity)
        }
        .background(DS.Color.background)
        .task { check(showResult: false) }
        .onChange(of: scenePhase) { _, phase in if phase == .active { check(showResult: false) } }
        .sheet(isPresented: $showingDeletion) { NavigationStack { DeleteAccountView() } }
    }

    private func check(showResult: Bool) {
        guard !working else { return }
        working = true
        error = nil
        Task {
            defer { working = false }
            do {
                let verified = try await auth.checkEmailVerification()
                if !verified, showResult {
                    error = "Verification is still pending. Open the latest email link and check again."
                }
            } catch {
                if showResult { self.error = "Couldn’t check verification. Connect and try again." }
            }
        }
    }

    private func resend() {
        guard !working else { return }
        working = true
        error = nil
        sent = false
        Task {
            defer { working = false }
            do {
                try await auth.sendVerification()
                sent = true
            }
            catch { self.error = error.localizedDescription }
        }
    }
}

struct MembershipView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @State private var code = ""
    @State private var joining = false
    @State private var joinError: String?
    @State private var showingDeletion = false
    @State private var showingCreate = false

    var body: some View {
        NavigationStack {
            Form {
                if let user = auth.currentUser {
                    Section("Signed in") {
                        Text(user.name).font(.headline)
                        Text(user.email).foregroundStyle(.secondary)
                        if auth.canDeleteAccount {
                            Button("Delete Account", role: .destructive) { showingDeletion = true }
                        }
                    }
                }
                if auth.checkingMembership { ProgressView("Checking team access") }
                if let warning = auth.localCleanupWarning {
                    Section("Device cleanup") {
                        Text(warning).font(.footnote)
                        Button("Dismiss") { auth.dismissLocalCleanupWarning() }
                    }
                }
                FormSaveError(message: auth.membershipError)
                if !auth.teams.isEmpty {
                    Section("Your teams") {
                        ForEach(auth.teams) { team in
                            Button {
                                auth.open(team)
                            } label: {
                                TeamIdentity(name: team.name, number: team.number)
                            }
                        }
                    }
                }
                Section {
                    if auth.teams.isEmpty {
                        Text("Have a workspace code from your administrator? Enter it below after signing in with the verified email they invited.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    TextField("Workspace code", text: $code)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button(joining ? "Accepting invitation" : "Accept Invitation") { join(code) }
                    .disabled(code.trimmed.isEmpty || joining || auth.checkingMembership)
                    FormSaveError(message: joinError)
                } header: {
                    Text("Join a team")
                } footer: {
                    Text("Your administrator must invite your verified email first, then share the workspace code.")
                }
                Section {
                    Button("Create a Team Workspace", systemImage: "plus.square.on.square") { showingCreate = true }
                        .disabled(joining || auth.checkingMembership)
                    Text("Anyone signed in with a verified email can create a new team. You become its first administrator and invite your teammates.")
                        .font(.footnote).foregroundStyle(.secondary)
                } header: {
                    Text("New team")
                }
                Button("Check Team Access Again") { Task { await auth.refreshMemberships() } }
                    .disabled(auth.checkingMembership || joining)
            }
            .navigationTitle("Team Access")
            .toolbar { Button("Sign Out", action: auth.signOut).disabled(joining) }
            .sheet(isPresented: $showingDeletion) { NavigationStack { DeleteAccountView() } }
            .sheet(isPresented: $showingCreate) { NavigationStack { CreateTeamView() } }
        }
    }

    private func join(_ workspaceCode: String) {
        guard !joining, !auth.checkingMembership else { return }
        joining = true
        joinError = nil
        Task {
            defer { joining = false }
            do { try await auth.acceptInvite(workspaceCode) }
            catch let error as WorkspaceError { joinError = error.localizedDescription }
            catch { joinError = "Couldn’t accept the invitation. Confirm your invited email and try again." }
        }
    }

}

private struct CreateTeamView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var number = ""
    @State private var code = "ftc-team-\(UUID().uuidString.prefix(6).lowercased())"
    @State private var working = false
    @State private var error: String?

    var body: some View {
        Form {
            Section("Team") {
                TextField("Team name", text: $name)
                TextField("FTC team number", text: $number)
                    .keyboardType(.numberPad)
            }
            Section("Workspace code") {
                TextField("Workspace code", text: $code)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Generate a new code", systemImage: "arrow.triangle.2.circlepath") {
                    code = "ftc-team-\(UUID().uuidString.prefix(6).lowercased())"
                }
                Text("Share this code only with teammates you invite. Each teammate signs in with a verified account using the exact email you invite, then enters this code.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            FormSaveError(message: error)
            Section {
                Text("You become the first administrator. Create the team, then invite members, scouts and viewers from Hub → Membership.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Create a Team")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }.disabled(working)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(working ? "Creating" : "Create") { create() }
                    .disabled(working || name.trimmed.isEmpty || number.trimmed.isEmpty || code.trimmed.isEmpty)
            }
        }
        .disabled(working)
    }

    private func create() {
        guard !working else { return }
        working = true
        error = nil
        Task {
            defer { working = false }
            do {
                try await auth.createTeam(name: name, number: number, code: code)
                dismiss()
            } catch {
                self.error = error.localizedDescription
            }
        }
    }
}
