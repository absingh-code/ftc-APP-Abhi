import SwiftUI

/// Actions that wait for first-time AI disclosure consent.
enum AIAssistAction {
    case ask
    case downloadModel
}

/// First-time AI disclosure. No on-device AI answer, film review or optional
/// model download starts until the user taps "I Agree". The disclosure names
/// every model provider and states exactly what leaves the device.
struct AIDataDisclosureView: View {
    let onAgree: () -> Void
    let onDecline: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    HStack(spacing: DS.Spacing.md) {
                        Image(systemName: "lock.shield")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(DS.Color.accent)
                            .accessibilityHidden(true)
                        Text("AI Data Disclosure")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(DS.Color.ink)
                            .accessibilityAddTraits(.isHeader)
                    }
                    Text("Please review how Local Assistant handles your data before you continue.")
                        .font(.body)
                        .foregroundStyle(DS.Color.ink)
                        .fixedSize(horizontal: false, vertical: true)

                    disclosureCard(
                        title: "Processed on your device",
                        icon: "iphone",
                        lines: [
                            "Your questions, selected team facts and film frames are processed on this device.",
                            "The app does not send your prompts, team data, images or personal information to a third-party AI service.",
                            "Apple Foundation Models runs on-device on supported devices. Apple Intelligence privacy terms apply.",
                            "The optional local MLX model runs on-device on supported physical iPhones after download.",
                        ]
                    )
                    disclosureCard(
                        title: "Only the model download uses the network",
                        icon: "arrow.down.circle",
                        lines: [
                            "If you choose the optional local MLX model, the app downloads open model files over HTTPS from Hugging Face at \(AppLinks.modelDownloadOrigin).",
                            "That download request sends only standard network information such as your IP address and device request headers. It does not include your questions, prompts, team facts, film frames or images.",
                            "No account, API key or personal profile is sent to Hugging Face. After download, answers are generated on-device and work offline.",
                        ]
                    )
                    disclosureCard(
                        title: "No training and no cloud history",
                        icon: "hand.raised",
                        lines: [
                            "Your prompts, film frames and replies are not used to train AI models and are not stored on a cloud AI service.",
                            "Content filters check inputs and outputs for sexual, hateful, harassing and dangerous content.",
                            "AI answers can be wrong. Always confirm official rules, scores and safety steps with their source.",
                        ]
                    )
                }
                .padding(DS.Spacing.xl)
                .frame(maxWidth: 560, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .background(DS.Color.background)
            .navigationTitle("Before You Continue")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Not Now") { decline() }
                        .accessibilityIdentifier("ai-disclosure-decline")
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: DS.Spacing.sm) {
                    Button("I Agree") { agree() }
                        .buttonStyle(HubPrimaryAction())
                        .accessibilityIdentifier("ai-disclosure-agree")
                    Text("You can read the Privacy Policy and Terms of Use in Settings → Legal & Support.")
                        .font(.caption)
                        .foregroundStyle(DS.Color.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DS.Spacing.lg)
                .background(.regularMaterial)
            }
        }
        .interactiveDismissDisabled()
    }

    private func disclosureCard(title: String, icon: String, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(DS.Color.ink)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .top, spacing: DS.Spacing.sm) {
                    Text("•").font(.footnote.weight(.bold)).foregroundStyle(DS.Color.accent)
                    Text(line)
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(DS.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }

    private func agree() {
        dismiss()
        onAgree()
    }

    private func decline() {
        dismiss()
        onDecline()
    }
}

/// Local, on-device record of a flagged AI answer. No report text is sent to a
/// server. Deleted with the account's local data.
struct AIOutputReport: Codable, Identifiable {
    let id: UUID
    let surface: String
    let reason: String
    let excerpt: String
    let date: Date
}

enum AIOutputReportStore {
    static let storageKey = "aiOutputReports"
    private static let limit = 100

    @MainActor
    static func record(surface: String, reason: String, excerpt: String) {
        var reports = load()
        reports.append(AIOutputReport(id: UUID(), surface: surface, reason: reason,
                                      excerpt: String(excerpt.prefix(500)), date: .now))
        if reports.count > limit { reports = Array(reports.suffix(limit)) }
        if let data = try? JSONEncoder().encode(reports) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    @MainActor
    static func load() -> [AIOutputReport] {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let reports = try? JSONDecoder().decode([AIOutputReport].self, from: data) else { return [] }
        return reports
    }
}

/// Visible Report / Flag action for an AI output. Saves a local report and
/// offers the Support page for follow-up.
struct AIReportView: View {
    let surface: String
    let excerpt: String
    @Environment(\.dismiss) private var dismiss
    @State private var reason = "Unsafe or harmful content"
    @State private var sent = false
    @State private var supportLink: WebLink?

    private let reasons = [
        "Unsafe or harmful content",
        "Sexual content",
        "Hateful or harassing content",
        "Inaccurate or dangerous advice",
        "Other concern",
    ]

    var body: some View {
        NavigationStack {
            Form {
                if sent {
                    Section {
                        Label("Report saved on this device", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(DS.Color.ready)
                        Text("This AI answer has been flagged. Local reports stay on this device and are removed when the account is deleted.")
                            .font(.footnote)
                    }
                    Section {
                        Button("Open Support") { supportLink = WebLink(url: AppLinks.SUPPORT_URL) }
                    } footer: {
                        Text("Use Support if you need a reply from the team. Do not include personal information in a public report.")
                    }
                    Section {
                        Button("Done") { dismiss() }.buttonStyle(HubPrimaryAction())
                    }
                } else {
                    Section("Flag this AI answer") {
                        Text("Surface: \(surface)")
                            .font(.footnote).foregroundStyle(DS.Color.muted)
                        Text("\"\(String(excerpt.prefix(300)))\"")
                            .font(.footnote)
                            .lineLimit(6)
                    }
                    Section("Reason") {
                        Picker("Reason", selection: $reason) {
                            ForEach(reasons, id: \.self) { item in Text(item).tag(item) }
                        }
                        .pickerStyle(.inline)
                        .labelsHidden()
                    }
                    Section {
                        Button("Submit Report") {
                            AIOutputReportStore.record(surface: surface, reason: reason, excerpt: excerpt)
                            sent = true
                        }
                        .buttonStyle(HubPrimaryAction())
                    } footer: {
                        Text("The report is stored only on this device. It helps document the issue and does not send the answer to a third party.")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(DS.Color.background)
            .navigationTitle("Report AI Answer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(sent ? "Done" : "Cancel") { dismiss() }
                }
            }
            .sheet(item: $supportLink) { link in
                SafariView(url: link.url).ignoresSafeArea()
            }
        }
    }
}

/// Persistent notice shown when the user has not agreed to the AI disclosure.
struct AIDisclosureNotice: View {
    let showDisclosure: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Label("AI data disclosure needed", systemImage: "lock.shield")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DS.Color.ink)
            Text("Review how Local Assistant processes your data before using AI answers, film review or the optional model download.")
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button("Review AI Data Disclosure", action: showDisclosure)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(DS.Color.accent)
                .frame(minHeight: 44)
        }
    }
}
