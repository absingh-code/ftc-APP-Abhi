import Foundation

/// Contact details and the few external links the app still needs. Legal and
/// support documents ship inside the app bundle (see `LegalDocument`), so
/// reading a policy never leaves the app and never opens GitHub.
enum AppLinks {
    /// Support, privacy requests and app issue reports all go to this address.
    static let CONTACT_EMAIL = "ftc36611@gmail.com"

    /// Bump this when the bundled legal documents change. People must agree to
    /// the current version once on each install before they can use the app.
    static let legalConsentVersion = 1

    /// Base names of the bundled Markdown documents in Resources.
    static let PRIVACY_RESOURCE = "legal-privacy-policy"
    static let TERMS_RESOURCE = "legal-terms-of-use"
    static let SUPPORT_RESOURCE = "legal-support"

    /// Builds a `mailto:` link that opens the Mail app with our address and a
    /// pre-filled subject. Contact rows never open a website.
    static func mailURL(subject: String) -> URL {
        let encoded = subject.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "Team%20Hub"
        return URL(string: "mailto:\(CONTACT_EMAIL)?subject=\(encoded)")
            ?? URL(string: "mailto:\(CONTACT_EMAIL)")!
    }

    static var supportMailURL: URL { mailURL(subject: "Team Hub Support") }
    static var privacyMailURL: URL { mailURL(subject: "Team Hub Privacy Request") }
    static var issueMailURL: URL { mailURL(subject: "Team Hub App Issue") }

    /// Canonical FIRST team profile shown from the team workspace.
    static func firstTeamURL(_ number: Int) -> URL? {
        URL(string: "https://ftc-events.firstinspires.org/team/\(number)")
    }

    /// Host that serves the optional on-device language model download. The
    /// disclosure names this host because the app contacts it only to download
    /// model weights, not to send prompts or personal data.
    static let modelDownloadOrigin = "huggingface.co"
}
