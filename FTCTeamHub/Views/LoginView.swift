import SwiftUI
import UIKit

/// Simple multicolor Google "G" mark for the Sign in with Google button.
private struct GoogleGLogo: View {
    var size: CGFloat = 20

    var body: some View {
        // Approximate official Google colors on a white tile (common for Sign in with Google).
        ZStack {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color.white)
                .frame(width: size + 6, height: size + 6)
                .shadow(color: .black.opacity(0.08), radius: 1, y: 0.5)
            Text("G")
                .font(.system(size: size * 0.85, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.26, green: 0.52, blue: 0.96), // blue
                            Color(red: 0.22, green: 0.73, blue: 0.33), // green
                            Color(red: 0.98, green: 0.74, blue: 0.02), // yellow
                            Color(red: 0.92, green: 0.26, blue: 0.21)  // red
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .accessibilityHidden(true)
    }
}

struct LoginView: View {
    @Environment(AuthenticationManager.self) private var authManager
    enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign In", signUp = "Create Account"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .signIn
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var role: TeamRole = .builder
    @State private var avatarColor: AvatarColor = .blue
    @State private var isSubmitting = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    header
                    Picker("Mode", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .onChange(of: mode) { _, _ in authManager.errorMessage = nil }

                    formFields.padding(.horizontal)
                    if mode == .signUp { profileSetup.padding(.horizontal) }

                    if let error = authManager.errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(error).font(.footnote).foregroundStyle(.red)
                            if let uid = authManager.pendingApprovalUID {
                                Text("Your Firebase UID").font(.caption.weight(.semibold))
                                Text(uid).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                                Button("Copy UID") { UIPasteboard.general.string = uid }
                                    .font(.caption.weight(.semibold))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    }

                    submitButton.padding(.horizontal)

                    HStack {
                        Rectangle().frame(height: 1).foregroundStyle(.quaternary)
                        Text("OR").font(.caption.weight(.medium)).foregroundStyle(.secondary)
                        Rectangle().frame(height: 1).foregroundStyle(.quaternary)
                    }.padding(.horizontal)

                    Button {
                        Task {
                            guard let presenter = Self.presentingViewController() else {
                                authManager.errorMessage = "Couldn't open Google sign-in. Close and reopen the app, then try again."
                                return
                            }
                            isSubmitting = true
                            await authManager.signInWithGoogle(presenting: presenter)
                            isSubmitting = false
                        }
                    } label: {
                        HStack(spacing: 12) {
                            GoogleGLogo(size: 18)
                            Text("Continue with Google")
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(.systemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(Color(.separator), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)
                    .disabled(isSubmitting)
                    .accessibilityLabel("Continue with Google")

                    Spacer(minLength: 24)
                }
                .padding(.top, 8)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Image(systemName: "shield.checkerboard")
                .font(.system(size: 40)).foregroundStyle(.tint).padding(.top, 32)
            Text("FTC Team Hub").font(.title2.bold())
            Text(mode == .signIn ? "Sign in to your team workspace" : "Create your team member account")
                .font(.subheadline).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var formFields: some View {
        VStack(spacing: 12) {
            if mode == .signUp {
                TextField("Full name", text: $name)
                    .textFieldStyle(.roundedBorder).textContentType(.name)
                    .textInputAutocapitalization(.words)
            }
            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder).textContentType(.emailAddress)
                .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)
                .textContentType(mode == .signUp ? .newPassword : .password)
        }
    }

    private var profileSetup: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Team Role").font(.caption).foregroundStyle(.secondary)
                Picker("Team Role", selection: $role) {
                    ForEach(TeamRole.allCases) { r in Label(r.rawValue, systemImage: r.systemImage).tag(r) }
                }
                .pickerStyle(.menu).frame(maxWidth: .infinity, alignment: .leading)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Avatar Color").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    ForEach(AvatarColor.allCases) { swatch in
                        Circle().fill(swatch.color).frame(width: 32, height: 32)
                            .overlay {
                                if avatarColor == swatch {
                                    Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white)
                                }
                            }
                            .onTapGesture {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                avatarColor = swatch
                            }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var submitButton: some View {
        Button {
            Task {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                isSubmitting = true
                switch mode {
                case .signIn:
                    await authManager.signIn(email: email, password: password)
                case .signUp:
                    await authManager.signUp(name: name, email: email, password: password, role: role, avatarColor: avatarColor)
                }
                isSubmitting = false
            }
        } label: {
            if isSubmitting { ProgressView().frame(maxWidth: .infinity) }
            else {
                Text(mode == .signIn ? "Sign In" : "Create Account")
                    .fontWeight(.semibold).frame(maxWidth: .infinity)
            }
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .disabled(!isValid || isSubmitting)
    }

    private var isValid: Bool {
        guard email.trimmingCharacters(in: .whitespacesAndNewlines).contains("@") else { return false }
        if mode == .signUp {
            return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && password.count >= 6
        }
        return !password.isEmpty
    }

    private static func presentingViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let keyWindow = scenes.flatMap(\.windows).first(where: \.isKeyWindow)
        var controller = keyWindow?.rootViewController
        while let presented = controller?.presentedViewController { controller = presented }
        return controller
    }
}

#Preview {
    let container = makePreviewContainer()
    let authManager = AuthenticationManager(modelContext: container.mainContext)
    return LoginView().modelContainer(container).environment(authManager)
}
