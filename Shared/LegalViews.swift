import SwiftUI

/// Legal and support documents that ship inside the app bundle. Opening a
/// document shows a local copy, so reading a policy never leaves the app.
enum LegalDocument: String, Identifiable, Equatable, Hashable {
    case privacy
    case terms
    case support

    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: return "Privacy Policy"
        case .terms: return "Terms of Use"
        case .support: return "Support"
        }
    }

    var resourceName: String {
        switch self {
        case .privacy: return AppLinks.PRIVACY_RESOURCE
        case .terms: return AppLinks.TERMS_RESOURCE
        case .support: return AppLinks.SUPPORT_RESOURCE
        }
    }
}

private enum LegalBlock {
    case title(String)
    case heading(String)
    case subheading(String)
    case bullet(String)
    case paragraph(String)
}

private enum LegalMarkdown {
    /// Small Markdown reader for the bundled documents. It handles headings,
    /// bullet lines, paragraphs and inline bold without a web view.
    static func blocks(from text: String) -> [LegalBlock] {
        var result: [LegalBlock] = []
        var paragraph: [String] = []
        func flush() {
            guard !paragraph.isEmpty else { return }
            result.append(.paragraph(paragraph.joined(separator: " ")))
            paragraph.removeAll()
        }
        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty {
                flush()
            } else if line == "---" {
                flush()
            } else if line.hasPrefix("### ") {
                flush()
                result.append(.subheading(String(line.dropFirst(4))))
            } else if line.hasPrefix("## ") {
                flush()
                result.append(.heading(String(line.dropFirst(3))))
            } else if line.hasPrefix("# ") {
                flush()
                result.append(.title(String(line.dropFirst(2))))
            } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
                flush()
                result.append(.bullet(String(line.dropFirst(2))))
            } else {
                paragraph.append(line)
            }
        }
        flush()
        return result
    }

    static func inline(_ value: String) -> AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: value, options: options)) ?? AttributedString(value)
    }
}

private struct LegalBlockView: View {
    let block: LegalBlock

    @ViewBuilder
    var body: some View {
        switch block {
        case .title(let text):
            Text(LegalMarkdown.inline(text))
                .font(.title2.weight(.bold))
                .foregroundStyle(DS.Color.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        case .heading(let text):
            Text(LegalMarkdown.inline(text))
                .font(.headline)
                .foregroundStyle(DS.Color.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, DS.Spacing.sm)
                .accessibilityAddTraits(.isHeader)
        case .subheading(let text):
            Text(LegalMarkdown.inline(text))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DS.Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        case .bullet(let text):
            HStack(alignment: .top, spacing: DS.Spacing.sm) {
                Text("•")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(DS.Color.accent)
                    .accessibilityHidden(true)
                Text(LegalMarkdown.inline(text))
                    .font(.footnote)
                    .foregroundStyle(DS.Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .paragraph(let text):
            Text(LegalMarkdown.inline(text))
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Scrollable reader for one bundled legal document.
struct LegalDocumentBody: View {
    let document: LegalDocument
    private let blocks: [LegalBlock]

    init(document: LegalDocument) {
        self.document = document
        if let url = Bundle.main.url(forResource: document.resourceName, withExtension: "md"),
           let text = try? String(contentsOf: url, encoding: .utf8) {
            blocks = LegalMarkdown.blocks(from: text)
        } else {
            blocks = []
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                if blocks.isEmpty {
                    Text("This document could not be loaded. Email \(AppLinks.CONTACT_EMAIL) for a copy.")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                } else {
                    ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                        LegalBlockView(block: block)
                    }
                    if document != .support {
                        Text("Questions? Email \(AppLinks.CONTACT_EMAIL).")
                            .font(.caption)
                            .foregroundStyle(DS.Color.muted)
                            .padding(.top, DS.Spacing.sm)
                    }
                }
            }
            .padding(DS.Spacing.xl)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
    }
}

/// In-app sheet that shows a bundled legal document with a Done button.
struct LegalDocumentSheet: View {
    let document: LegalDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            LegalDocumentBody(document: document)
                .background(DS.Color.background.ignoresSafeArea())
                .navigationTitle(document.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}

/// Tappable legal link with a 44 × 44 pt hit area. It opens the bundled
/// document in an in-app sheet; nothing leaves the app.
struct LegalLinkButton: View {
    let title: String
    let document: LegalDocument
    var identifier: String? = nil
    @State private var openDocument: LegalDocument?

    var body: some View {
        Button {
            openDocument = document
        } label: {
            Text(title)
                .font(.footnote.weight(.semibold))
                .underline()
                .foregroundStyle(DS.Color.accent)
                .padding(.horizontal, 4)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint("Opens in the app")
        .accessibilityIdentifier(identifier ?? "legal-link-\(title)")
        .sheet(item: $openDocument) { item in
            LegalDocumentSheet(document: item)
        }
    }
}

/// Legal line shown below sign-in and account creation buttons. Legacy name is
/// kept so the sign-in layout and tests stay stable.
struct LegalConsentFooter: View {
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if textSize.isAccessibilitySize {
                Text("By continuing, you agree to our")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 4)
                LegalLinkButton(title: "Terms of Use", document: .terms, identifier: "legal-terms-link")
                HStack(spacing: 0) {
                    Text("and").font(.footnote).foregroundStyle(DS.Color.muted)
                    LegalLinkButton(title: "Privacy Policy", document: .privacy, identifier: "legal-privacy-link")
                    Text(".").font(.footnote).foregroundStyle(DS.Color.muted)
                }
            } else {
                Text("By continuing, you agree to our")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
                HStack(spacing: 0) {
                    LegalLinkButton(title: "Terms of Use", document: .terms, identifier: "legal-terms-link")
                    Text("and").font(.footnote).foregroundStyle(DS.Color.muted)
                    LegalLinkButton(title: "Privacy Policy", document: .privacy, identifier: "legal-privacy-link")
                    Text(".").font(.footnote).foregroundStyle(DS.Color.muted)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }
}

/// Explicit opt-in used when a person creates an account. The Agree button on
/// the first-launch gate covers general use; this toggle makes consent clear
/// at the moment of account creation.
struct LegalAgreementToggle: View {
    @Binding var isOn: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                isOn.toggle()
            } label: {
                HStack(alignment: .center, spacing: DS.Spacing.sm) {
                    Image(systemName: isOn ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundStyle(isOn ? DS.Color.accent : DS.Color.muted)
                        .accessibilityHidden(true)
                    Text("I agree to the Terms of Use and Privacy Policy")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DS.Color.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Agree to the Terms of Use and Privacy Policy")
            .accessibilityValue(isOn ? "Agreed" : "Not agreed")
            .accessibilityAddTraits(isOn ? [.isSelected] : [])
            .accessibilityIdentifier("legal-agree-toggle")
            HStack(spacing: 0) {
                LegalLinkButton(title: "Terms of Use", document: .terms, identifier: "legal-agree-terms-link")
                Text("·").font(.footnote).foregroundStyle(DS.Color.muted)
                LegalLinkButton(title: "Privacy Policy", document: .privacy, identifier: "legal-agree-privacy-link")
            }
            .padding(.leading, 28)
        }
    }
}

/// Settings row that opens a bundled legal document in an in-app sheet.
struct LegalDocumentRow: View {
    let title: String
    let systemImage: String
    let document: LegalDocument
    var identifier: String? = nil
    @State private var openDocument: LegalDocument?

    var body: some View {
        Button {
            openDocument = document
        } label: {
            HStack(spacing: DS.Spacing.md) {
                Label(title, systemImage: systemImage)
                    .foregroundStyle(DS.Color.ink)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DS.Color.muted)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint("Opens in the app")
        .accessibilityIdentifier(identifier ?? "legal-row-\(title)")
        .sheet(item: $openDocument) { item in
            LegalDocumentSheet(document: item)
        }
    }
}

/// Contact row that opens the Mail app to ftc36611@gmail.com. No website.
struct ContactSupportRow: View {
    let title: String
    let systemImage: String
    let subject: String
    var identifier: String? = nil
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            openURL(AppLinks.mailURL(subject: subject))
        } label: {
            HStack(spacing: DS.Spacing.md) {
                Label(title, systemImage: systemImage)
                    .foregroundStyle(DS.Color.ink)
                Spacer(minLength: 0)
                Image(systemName: "envelope")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DS.Color.muted)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint("Opens Mail to email \(AppLinks.CONTACT_EMAIL)")
        .accessibilityIdentifier(identifier ?? "contact-row-\(title)")
    }
}

/// First-launch agreement gate. New installs must read and accept the Privacy
/// Policy and Terms of Use before the sign-in screen appears. It is skipped in
/// UI-testing launches, which use fixture accounts.
struct LegalConsentGateView: View {
    @Binding var accepted: Bool
    @State private var declined = false

    var body: some View {
        ZStack {
            DS.Color.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.xl) {
                    HStack(spacing: DS.Spacing.md) {
                        HubMarkView(size: 30)
                        ConsoleEyebrow(text: "FTC · Team Workspace")
                    }
                    Text("Before you start")
                        .font(.system(.largeTitle, design: .default).weight(.bold))
                        .tracking(-1.2)
                        .foregroundStyle(DS.Color.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text("Team Hub is a private workspace for your FIRST Tech Challenge team. It is 100% free: no ads, no in-app purchases and no tracking. We do not sell your data.")
                        .font(.body)
                        .foregroundStyle(DS.Color.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: 0) {
                        LegalDocumentRow(title: "Privacy Policy", systemImage: "hand.raised",
                                         document: LegalDocument.privacy, identifier: "gate-privacy-policy")
                        HubHairline()
                        LegalDocumentRow(title: "Terms of Use", systemImage: "doc.text",
                                         document: LegalDocument.terms, identifier: "gate-terms-of-use")
                        HubHairline()
                        ContactSupportRow(title: "Contact Support", systemImage: "envelope",
                                          subject: "Team Hub Support", identifier: "gate-contact-support")
                    }
                    .padding(.horizontal, DS.Spacing.lg)
                    .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                            .strokeBorder(DS.Color.hairline, lineWidth: 1)
                    }
                    Button("Agree & Continue") { accepted = true }
                        .buttonStyle(HubPrimaryAction())
                        .accessibilityIdentifier("legal-gate-agree")
                    Button("Decline") { declined = true }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DS.Color.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .accessibilityIdentifier("legal-gate-decline")
                    Text("You must agree to the Privacy Policy and Terms of Use to use Team Hub. Privacy questions: \(AppLinks.CONTACT_EMAIL).")
                        .font(.caption)
                        .foregroundStyle(DS.Color.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DS.Spacing.xxl)
                .frame(maxWidth: 520, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .alert("Agreement required", isPresented: $declined) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Team Hub cannot be used without agreeing to the Privacy Policy and Terms of Use.")
        }
    }
}
