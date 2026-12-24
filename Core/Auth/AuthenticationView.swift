import AuthenticationServices
import SwiftUI

// Clamp before converting to Int so invalid or extreme dates cannot trap.
enum VerificationCooldown {
    static func seconds(until date: Date, now: Date) -> Int {
        let interval = date.timeIntervalSinceNow
        guard interval.isFinite, interval > 0 else { return 0 }
        return Int(ceil(min(interval, 60)))
    }
}

struct AuthenticationView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.colorScheme) private var colorScheme
    @State private var email = ""
    @State private var showingEmail = false
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 54

    var body: some View {
        ZStack {
            DS.Color.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: textSize.isAccessibilitySize ? DS.Spacing.lg : DS.Spacing.xxxl) {
                    brand
                    notices
                    hero
                    actions
                }
                .frame(maxWidth: 460, alignment: .leading)
                .padding(.horizontal, textSize.isAccessibilitySize ? DS.Spacing.lg : DS.Spacing.xxl)
                .padding(.top, textSize.isAccessibilitySize ? DS.Spacing.lg : 56)
                .padding(.bottom, DS.Spacing.xxxl)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $showingEmail) { EmailAccountView(email: $email) }
    }

    private var brand: some View {
        HStack(spacing: DS.Spacing.md) {
            HubMarkView(size: 26)
            Text("FTC · TEAM WORKSPACE")
                .font(.caption2.weight(.semibold))
                .tracking(1.3)
                .foregroundStyle(DS.Color.muted)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Team Hub, FTC team workspace")
    }

    @ViewBuilder private var notices: some View {
        if let notice = auth.accountDeletionNotice {
            noticeCard(title: "Account deleted", icon: "checkmark.circle", detail: notice) {
                auth.dismissAccountDeletionNotice()
            }
        }
        if let warning = auth.localCleanupWarning {
            noticeCard(title: "Device cleanup needs attention", icon: "exclamationmark.triangle", detail: warning,
                       tone: DS.Color.signal) {
                auth.dismissLocalCleanupWarning()
            }
        }
    }

    private func noticeCard(title: String, icon: String, detail: String, tone: Color = DS.Color.ink,
                            dismiss: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tone)
            Text(detail).font(.footnote).foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button("Dismiss", action: dismiss)
                .font(.footnote.weight(.semibold))
        }
        .padding(DS.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            if auth.pendingInviteCode != nil {
                Label("Invite link ready. Sign in to join your team.", systemImage: "link")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(DS.Color.accent)
                    .padding(.horizontal, DS.Spacing.md)
                    .padding(.vertical, DS.Spacing.sm)
                    .overlay { Capsule().strokeBorder(DS.Color.hairline, lineWidth: 1) }
            }
            Text("Team Hub")
                .font(.system(size: textSize.isAccessibilitySize ? min(heroSize, 64) : heroSize, weight: .bold))
                .tracking(textSize.isAccessibilitySize ? -0.8 : -2.0)
                .foregroundStyle(DS.Color.ink)
                .accessibilityAddTraits(.isHeader)
            Text("Plan the build, run the match and keep every record in one place.")
                .font(.body)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            HubHairline().padding(.top, DS.Spacing.xs)
        }
    }

    @ViewBuilder private var actions: some View {
        if auth.isEmailConfigured || auth.isGoogleConfigured || auth.isAppleConfigured {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                if auth.isEmailConfigured {
                    Button { showingEmail = true } label: {
                        if textSize.isAccessibilitySize {
                            Text("Continue with Email").fixedSize(horizontal: false, vertical: true)
                        } else {
                            Label("Continue with Email", systemImage: "envelope")
                        }
                    }
                    .buttonStyle(HubPrimaryAction())
                    .accessibilityLabel("Continue with Email")
                    .disabled(auth.isSigningIn)
                }
                if auth.isGoogleConfigured || auth.isAppleConfigured {
                    HStack(spacing: DS.Spacing.sm) {
                        HubHairline()
                        Text("OR")
                            .font(.caption2.weight(.semibold))
                            .tracking(1.2)
                            .foregroundStyle(DS.Color.muted)
                        HubHairline()
                    }
                    .accessibilityHidden(true)
                }
                if auth.isAppleConfigured {
                    SignInWithAppleButton(.signIn) { request in
                        auth.prepareAppleRequest(request)
                    } onCompletion: { result in
                        Task { await auth.signInWithApple(result) }
                    }
                    .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                    .frame(maxWidth: .infinity, minHeight: DS.Control.editorial)
                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
                    .accessibilityIdentifier("apple-sign-in")
                    .disabled(auth.isSigningIn)
                }
                if auth.isGoogleConfigured {
                    Button {
                        Task { await auth.signIn() }
                    } label: {
                        GoogleButtonLabel()
                    }
                    .buttonStyle(HubSecondaryAction(minHeight: DS.Control.editorial, font: .headline))
                    .accessibilityLabel("Sign in with Google")
                    .accessibilityIdentifier("google-sign-in")
                    .disabled(auth.isSigningIn)
                }
                LegalConsentFooter()
                if auth.isSigningIn {
                    HStack(spacing: DS.Spacing.sm) {
                        ProgressView()
                        Text("Signing in").font(.footnote).foregroundStyle(DS.Color.muted)
                    }
                }
                if case .error(let message) = auth.authState { FormSaveError(message: message) }
                Label("Private team workspaces · Create or join with a workspace code", systemImage: "lock")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            DataNotice(title: "Sign-in unavailable",
                       detail: "Contact your team administrator for a build connected to the team workspace.",
                       icon: "person.crop.circle.badge.exclamationmark", retry: nil)
        }
    }
}

private struct EmailAccountView: View {
    enum Step { case signIn, create, reset }
    enum Field { case name, email, password }

    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @Binding var email: String
    @State private var password = ""
    @State private var name = ""
    @State private var agreedToLegal = false
    @State private var step = Step.signIn
    @State private var working = false
    @State private var message: String?
    @State private var resetSent = false
    @FocusState private var focus: Field?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(.title2.weight(.bold))
                            .tracking(-0.6)
                            .foregroundStyle(DS.Color.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(subtitle)
                            .font(.footnote)
                            .foregroundStyle(DS.Color.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if step == .create {
                        HubInputField(focused: focus == .name, invalid: message != nil) {
                            TextField("Your name", text: $name)
                                .textContentType(.name)
                                .textInputAutocapitalization(.words)
                                .submitLabel(.next)
                                .focused($focus, equals: .name)
                                .onSubmit { focus = .email }
                        }
                    }
                    HubInputField(focused: focus == .email, invalid: message != nil) {
                        TextField("Email address", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.next)
                            .focused($focus, equals: .email)
                            .onSubmit { if step != .reset { focus = .password } }
                    }
                    if step != .reset {
                        HubInputField(focused: focus == .password, invalid: message != nil) {
                            SecureField("Password", text: $password)
                                .textContentType(step == .create ? .newPassword : .password)
                                .submitLabel(.go)
                                .focused($focus, equals: .password)
                                .onSubmit(submit)
                        }
                    }
                    FormSaveError(message: message)
                    if resetSent {
                        Label("If this address can receive a reset link, it will arrive by email.", systemImage: "checkmark.circle")
                            .font(.footnote)
                            .foregroundStyle(DS.Color.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Button(action: submit) {
                        HStack(spacing: DS.Spacing.sm) {
                            if working { ProgressView().tint(DS.Color.onAction) }
                            Text(working ? "Working…" : title)
                        }
                    }
                    .buttonStyle(HubPrimaryAction())
                    .disabled(working || resetSent || (step == .create && !canCreateAccount))
                    if step == .create && !agreedToLegal {
                        Text("Agree to the Terms of Use and Privacy Policy to create an account.")
                            .font(.footnote)
                            .foregroundStyle(DS.Color.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(spacing: 0) {
                        if step == .signIn {
                            secondaryRow("Create an Account") { move(to: .create) }
                            HubHairline()
                            secondaryRow("Forgot Password?") { move(to: .reset) }
                        } else {
                            secondaryRow("Back to Sign In") { move(to: .signIn) }
                        }
                    }
                    .padding(.horizontal, DS.Spacing.lg)
                    .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                            .strokeBorder(DS.Color.hairline, lineWidth: 1)
                    }
                    .disabled(working)
                    if step == .create {
                        LegalAgreementToggle(isOn: $agreedToLegal)
                    } else {
                        LegalConsentFooter()
                    }
                }
                .padding(DS.Spacing.xxl)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
            .background(DS.Color.background)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.disabled(working) } }
            .interactiveDismissDisabled(working)
        }
    }

    private func secondaryRow(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(DS.Color.ink)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DS.Color.muted)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var title: String {
        switch step {
        case .signIn: "Sign In with Email"
        case .create: "Create Account"
        case .reset: "Send Reset Link"
        }
    }

    private var subtitle: String {
        switch step {
        case .signIn: "Use the verified email that your team invited."
        case .create: "Create an account with your email, then verify it to join or create a team."
        case .reset: "Enter your email and we’ll send a link to choose a new password."
        }
    }

    private var canCreateAccount: Bool {
        let trimmed = name.trimmed
        return !trimmed.isEmpty && trimmed.unicodeScalars.count <= 120 && agreedToLegal
    }

    private func move(to destination: Step) {
        password = ""
        name = ""
        agreedToLegal = false
        message = nil
        resetSent = false
        step = destination
    }

    private func submit() {
        guard !working, !resetSent else { return }
        if step == .create {
            guard canCreateAccount else {
                message = "Enter your name and agree to the Terms of Use and Privacy Policy to create an account."
                return
            }
        }
        working = true
        message = nil
        Task {
            defer { working = false }
            do {
                if step == .reset {
                    try await auth.sendPasswordReset(email: email)
                    resetSent = true
                } else {
                    try await auth.authenticate(email: email, password: password, create: step == .create,
                                                name: step == .create ? name : nil)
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
        ZStack {
            DS.Color.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    HStack(spacing: DS.Spacing.md) {
                        HubMarkView(size: 26)
                        Text("FTC · TEAM WORKSPACE")
                            .font(.caption2.weight(.semibold))
                            .tracking(1.3)
                            .foregroundStyle(DS.Color.muted)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Team Hub, FTC team workspace")
                    Text("Verify your email")
                        .font(.system(.largeTitle, design: .default).weight(.bold))
                        .tracking(-1.4)
                        .foregroundStyle(DS.Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                        Text("We sent a verification link to \(address).")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(DS.Color.ink)
                        Text("Open the link, then return here. If it has expired, request a new one.")
                            .font(.subheadline)
                            .foregroundStyle(DS.Color.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(DS.Spacing.xl)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                            .strokeBorder(DS.Color.hairline, lineWidth: 1)
                    }
                    Button("I’ve Verified My Email") { check(showResult: true) }
                        .buttonStyle(HubPrimaryAction())
                        .disabled(working)
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let wait = VerificationCooldown.seconds(until: auth.verificationResendAt, now: context.date)
                        Button(wait > 0 ? "Resend in \(wait)s" : "Send Verification Link") { resend() }
                            .buttonStyle(HubSecondaryAction())
                            .disabled(working || wait > 0)
                    }
                    VStack(spacing: 0) {
                        Button {
                            auth.signOut()
                        } label: {
                            Text("Use a Different Email")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(DS.Color.ink)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(working)
                        if auth.canDeleteAccount {
                            HubHairline()
                            Button(role: .destructive) {
                                showingDeletion = true
                            } label: {
                                Text("Delete Account")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .disabled(working)
                        }
                    }
                    .padding(.horizontal, DS.Spacing.lg)
                    .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                            .strokeBorder(DS.Color.hairline, lineWidth: 1)
                    }
                    if let warning = auth.localCleanupWarning {
                        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                            Label("Device cleanup needs attention", systemImage: "exclamationmark.triangle")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(DS.Color.signal)
                            Text(warning).font(.footnote).foregroundStyle(DS.Color.muted)
                            Button("Dismiss") { auth.dismissLocalCleanupWarning() }
                                .font(.footnote.weight(.semibold))
                        }
                    }
                    if working {
                        HStack(spacing: DS.Spacing.sm) {
                            ProgressView()
                            Text("Checking").font(.footnote).foregroundStyle(DS.Color.muted)
                        }
                    }
                    if sent {
                        Label("Verification link sent.", systemImage: "checkmark.circle")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(DS.Color.ready)
                    }
                    FormSaveError(message: error)
                    LegalConsentFooter()
                }
                .frame(maxWidth: 460, alignment: .leading)
                .padding(DS.Spacing.xxl)
                .frame(maxWidth: .infinity)
            }
        }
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
            } catch { self.error = error.localizedDescription }
        }
    }
}

/// Focused dual-mode onboarding: join with an invitation code or create a new
/// team, without leaving the screen. Inline validation replaces error alerts.
struct MembershipView: View {
    enum Mode: Hashable { case join, create }
    enum Field { case joinCode, teamName, teamNumber, workspaceCode }

    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var mode: Mode = .join
    @State private var code = ""
    @State private var name = ""
    @State private var number = ""
    @State private var newCode = makeWorkspaceCode()
    @State private var joining = false
    @State private var creating = false
    @State private var joinError: String?
    @State private var createError: String?
    @State private var showingDeletion = false
    @FocusState private var focus: Field?

    private var busy: Bool { joining || creating || auth.checkingMembership }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Color.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                        header
                        if !auth.teams.isEmpty { teamsSection }
                        HubSegmentedPill(
                            options: [
                                HubSegment(value: Mode.join, title: "Join a Team"),
                                HubSegment(value: Mode.create, title: "Create a Team"),
                            ],
                            selection: $mode
                        )
                        .disabled(busy)
                        Group {
                            if mode == .join { joinCard } else { createCard }
                        }
                        accountFooter
                    }
                    .padding(.horizontal, DS.Spacing.xl)
                    .padding(.top, DS.Spacing.md)
                    .padding(.bottom, DS.Spacing.xxxl)
                    .frame(maxWidth: 520, alignment: .leading)
                    .frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Team Access")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Sign Out", action: auth.signOut).disabled(busy)
                }
            }
            .sheet(isPresented: $showingDeletion) { NavigationStack { DeleteAccountView() } }
            .task(id: auth.pendingInviteCode) { await autoJoinPendingInvite() }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack(spacing: DS.Spacing.sm) {
                HubMarkView(size: 22)
                ConsoleEyebrow(text: "Team access")
            }
            Text(auth.teams.isEmpty ? "Start with your team." : "Pick up where you left off.")
                .font(.system(.largeTitle, design: .default).weight(.bold))
                .tracking(-1.4)
                .foregroundStyle(DS.Color.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let user = auth.currentUser {
                Text("Signed in as \(user.name) · \(user.email)")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let pending = auth.pendingInviteCode {
                VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                    Label("Invite link ready: \(pending)", systemImage: "link")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DS.Color.accent)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Remove invite") {
                        auth.clearPendingInvite()
                        code = ""
                        joinError = nil
                    }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.plain)
                    .foregroundStyle(DS.Color.accent)
                    .frame(minHeight: 44)
                    .accessibilityHint("Stops keeping this invite link ready on this device")
                }
            }
            if auth.checkingMembership {
                HStack(spacing: DS.Spacing.sm) {
                    ProgressView()
                    Text("Checking team access").font(.footnote).foregroundStyle(DS.Color.muted)
                }
            }
            FormSaveError(message: auth.membershipError)
            if let warning = auth.localCleanupWarning {
                VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                    Label("Device cleanup needs attention", systemImage: "exclamationmark.triangle")
                        .font(.subheadline.weight(.semibold))
                    Text(warning).font(.footnote).foregroundStyle(DS.Color.muted)
                    Button("Dismiss") { auth.dismissLocalCleanupWarning() }
                        .font(.footnote.weight(.semibold))
                }
            }
        }
    }

    private var teamsSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            ConsoleEyebrow(text: "Your teams")
            VStack(spacing: 0) {
                ForEach(Array(auth.teams.enumerated()), id: \.element.id) { index, team in
                    Button {
                        auth.open(team)
                    } label: {
                        HStack(spacing: DS.Spacing.md) {
                            TeamIdentity(name: team.name, number: team.number)
                            Spacer(minLength: DS.Spacing.sm)
                            Image(systemName: "arrow.up.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(DS.Color.muted)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, DS.Spacing.md)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(HubPressStyle())
                    .disabled(busy)
                    .accessibilityHint("Open this team")
                    if index < auth.teams.count - 1 { HubHairline() }
                }
            }
            .padding(.horizontal, DS.Spacing.lg)
            .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
            }
        }
    }

    // MARK: Join

    private var codeProblem: String? {
        let value = code.trimmed
        guard !value.isEmpty else { return nil }
        return AuthenticationViewModel.workspaceCode(value) == nil
            ? "Use 4–64 letters, numbers or hyphens, with no spaces." : nil
    }

    private var canJoin: Bool {
        AuthenticationViewModel.workspaceCode(code) != nil && !busy
    }

    private var joinCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Join your team")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(DS.Color.ink)
                Text("Enter the workspace code from your administrator. Use the verified email they invited.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Workspace code")
                HubInputField(focused: focus == .joinCode, invalid: codeProblem != nil || joinError != nil) {
                    TextField("Workspace code", text: $code)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .focused($focus, equals: .joinCode)
                        .onSubmit { Task { await join() } }
                        .onChange(of: code) { _, _ in joinError = nil }
                }
                FormSaveError(message: joinError ?? codeProblem)
            }
            Button {
                Task { await join() }
            } label: {
                HStack(spacing: DS.Spacing.sm) {
                    if joining { ProgressView().tint(DS.Color.onAction) }
                    Text(joining ? "Accepting invitation" : "Accept Invitation")
                }
            }
            .buttonStyle(HubPrimaryAction())
            .disabled(!canJoin)
            Text("Your administrator must invite your verified email first, then share the workspace code.")
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button("Check Team Access Again") {
                Task { await auth.refreshMemberships() }
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(DS.Color.accent)
            .frame(minHeight: 44)
            .disabled(busy)
        }
        .padding(DS.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }

    // MARK: Create

    private var nameProblem: String? {
        let value = name.trimmed
        guard !value.isEmpty else { return nil }
        return value.unicodeScalars.count > 80 ? "Keep the team name to 80 characters or fewer." : nil
    }

    private var numberProblem: String? {
        let value = number.trimmed
        guard !value.isEmpty else { return nil }
        guard value.allSatisfy(\.isNumber), let teamNumber = Int(value), (1...999_999).contains(teamNumber) else {
            return "Use an FTC team number from 1 to 999999."
        }
        return nil
    }

    private var newCodeProblem: String? {
        AuthenticationViewModel.workspaceCode(newCode) == nil
            ? "Use 4–64 letters, numbers or hyphens." : nil
    }

    private var canCreate: Bool {
        !name.trimmed.isEmpty && nameProblem == nil
            && !number.trimmed.isEmpty && numberProblem == nil
            && newCodeProblem == nil && !busy
    }

    private var createCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Create a team")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(DS.Color.ink)
                Text("You become the first administrator. Invite teammates after your workspace opens.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Team name")
                HubInputField(focused: focus == .teamName, invalid: nameProblem != nil) {
                    TextField("Team name", text: $name)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.next)
                        .focused($focus, equals: .teamName)
                        .onSubmit { focus = .teamNumber }
                        .onChange(of: name) { _, _ in createError = nil }
                }
                FormSaveError(message: nameProblem)
            }
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "FTC team number")
                HubInputField(focused: focus == .teamNumber, invalid: numberProblem != nil) {
                    TextField("FTC team number", text: $number)
                        .keyboardType(.numberPad)
                        .focused($focus, equals: .teamNumber)
                        .onChange(of: number) { _, _ in createError = nil }
                }
                FormSaveError(message: numberProblem)
            }
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Workspace code")
                HubInputField(focused: focus == .workspaceCode, invalid: newCodeProblem != nil) {
                    TextField("Workspace code", text: $newCode)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focus, equals: .workspaceCode)
                        .onChange(of: newCode) { _, _ in createError = nil }
                }
                FormSaveError(message: newCodeProblem)
                HStack(spacing: DS.Spacing.sm) {
                    HubCopyPill(text: AuthenticationViewModel.workspaceCode(newCode) ?? newCode, label: "Copy code")
                    Button {
                        newCode = makeWorkspaceCode()
                        createError = nil
                    } label: {
                        Label("New code", systemImage: "arrow.triangle.2.circlepath")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(DS.Color.ink)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 44)
                            .background(DS.Color.raised, in: Capsule())
                            .overlay { Capsule().strokeBorder(DS.Color.hairline, lineWidth: 1) }
                    }
                    .buttonStyle(HubPressStyle())
                    .disabled(busy)
                }
                Text("Share this code only with teammates you invite. They sign in with the exact email you invite, then enter this code.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FormSaveError(message: createError)
            Button {
                Task { await create() }
            } label: {
                HStack(spacing: DS.Spacing.sm) {
                    if creating { ProgressView().tint(DS.Color.onAction) }
                    Text(creating ? "Creating team" : "Create Team")
                }
            }
            .buttonStyle(HubPrimaryAction())
            .disabled(!canCreate)
        }
        .padding(DS.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }

    private var accountFooter: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HubHairline()
            HStack(alignment: .center, spacing: DS.Spacing.md) {
                if let user = auth.currentUser {
                    Text("Signed in as \(user.email.isEmpty ? user.name : user.email)")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength: DS.Spacing.sm)
                if auth.canDeleteAccount {
                    Button("Delete Account", role: .destructive) { showingDeletion = true }
                        .font(.footnote.weight(.semibold))
                        .disabled(busy)
                }
            }
            LegalConsentFooter()
        }
    }

    // MARK: Actions

    @MainActor
    private func join(_ override: String? = nil) async {
        guard !busy else { return }
        let input = override ?? code
        guard AuthenticationViewModel.workspaceCode(input) != nil else { return }
        joining = true
        joinError = nil
        defer { joining = false }
        do {
            try await auth.acceptInvite(input)
        } catch let error as WorkspaceError {
            joinError = error.localizedDescription
        } catch {
            joinError = "Couldn’t accept the invitation. Confirm your invited email and try again."
        }
    }

    @MainActor
    private func create() async {
        guard canCreate else { return }
        creating = true
        createError = nil
        defer { creating = false }
        do {
            try await auth.createTeam(name: name, number: number, code: newCode)
        } catch {
            createError = error.localizedDescription
        }
    }

    @MainActor
    private func autoJoinPendingInvite() async {
        guard let pending = auth.pendingInviteCode else { return }
        var waits = 0
        while busy && waits < 100 && !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(50))
            waits += 1
        }
        guard !busy, auth.pendingInviteCode == pending else { return }
        mode = .join
        code = pending
        await join(pending)
    }
}

/// Hairline input container with an accent focus ring and error state.
struct HubInputField<Content: View>: View {
    let focused: Bool
    let invalid: Bool
    let content: Content

    init(focused: Bool, invalid: Bool, @ViewBuilder content: () -> Content) {
        self.focused = focused
        self.invalid = invalid
        self.content = content()
    }

    var body: some View {
        content
            .textFieldStyle(.plain)
            .font(.body)
            .foregroundStyle(DS.Color.ink)
            .padding(.horizontal, DS.Spacing.lg)
            .frame(minHeight: DS.Control.field)
            .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                    .strokeBorder(invalid ? DS.Color.allianceRed : (focused ? DS.Color.accent : DS.Color.hairline),
                                  lineWidth: focused || invalid ? 1.5 : 1)
            }
            .animation(.easeOut(duration: 0.2), value: focused)
            .animation(.easeOut(duration: 0.2), value: invalid)
    }
}

private func makeWorkspaceCode() -> String {
    "ftc-team-\(UUID().uuidString.prefix(6).lowercased())"
}
