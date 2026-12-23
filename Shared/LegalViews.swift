import SafariServices
import SwiftUI

/// Identifiable wrapper so a URL can drive `.sheet(item:)`.
struct WebLink: Identifiable, Hashable {
    let url: URL
    var id: String { url.absoluteString }
}

/// In-app Safari browser used for legal and support links so users stay in the
/// app and can return with the standard Done button.
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.preferredControlTintColor = UIColor(DS.Color.accent)
        controller.dismissButtonStyle = .done
        return controller
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

/// Tappable legal link with a minimum 44 × 44 pt hit area and readable color in
/// both Light and Dark Mode. Each link opens in an in-app Safari sheet.
struct LegalLinkButton: View {
    let title: String
    let url: URL
    var identifier: String? = nil
    @State private var browserLink: WebLink?

    var body: some View {
        Button {
            browserLink = WebLink(url: url)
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
        .sheet(item: $browserLink) { link in
            SafariView(url: link.url).ignoresSafeArea()
        }
    }
}

/// Legal consent line shown directly below sign-in and account creation
/// buttons. Each link opens in an in-app Safari sheet.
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
                LegalLinkButton(title: "Terms of Use", url: AppLinks.TERMS_URL, identifier: "legal-terms-link")
                HStack(spacing: 0) {
                    Text("and").font(.footnote).foregroundStyle(DS.Color.muted)
                    LegalLinkButton(title: "Privacy Policy", url: AppLinks.PRIVACY_POLICY_URL, identifier: "legal-privacy-link")
                    Text(".").font(.footnote).foregroundStyle(DS.Color.muted)
                }
            } else {
                Text("By continuing, you agree to our")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
                HStack(spacing: 0) {
                    LegalLinkButton(title: "Terms of Use", url: AppLinks.TERMS_URL, identifier: "legal-terms-link")
                    Text("and").font(.footnote).foregroundStyle(DS.Color.muted)
                    LegalLinkButton(title: "Privacy Policy", url: AppLinks.PRIVACY_POLICY_URL, identifier: "legal-privacy-link")
                    Text(".").font(.footnote).foregroundStyle(DS.Color.muted)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }
}

/// A settings row that opens a legal or support page in the in-app browser.
struct LegalBrowserRow: View {
    let title: String
    let systemImage: String
    let url: URL
    var identifier: String? = nil
    @State private var browserLink: WebLink?

    var body: some View {
        Button {
            browserLink = WebLink(url: url)
        } label: {
            HStack(spacing: DS.Spacing.md) {
                Label(title, systemImage: systemImage)
                    .foregroundStyle(DS.Color.ink)
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DS.Color.muted)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityIdentifier(identifier ?? "legal-row-\(title)")
        .sheet(item: $browserLink) { link in
            SafariView(url: link.url).ignoresSafeArea()
        }
    }
}
