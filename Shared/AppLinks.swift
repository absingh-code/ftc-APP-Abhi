import Foundation

/// Single source of truth for every legal, support and external link shown in
/// the app. Replace the three legal constants below with your live hosted URLs
/// before App Store submission; no other source file needs to change.
enum AppLinks {
    /// Public Privacy Policy. Replace with your live hosted URL before release.
    static let PRIVACY_POLICY_URL = URL(string: "https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/privacy-policy.md")!

    /// Public Terms of Use. Replace with your live hosted URL before release.
    static let TERMS_URL = URL(string: "https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/terms-of-use.md")!

    /// Support and contact page. Replace with your live hosted URL before release.
    static let SUPPORT_URL = URL(string: "https://github.com/absingh-code/ftc-APP-Abhi/blob/main/docs/app-store/support.md")!

    /// Public issue tracker for app bug reports and feature requests.
    static let ISSUES_URL = URL(string: "https://github.com/absingh-code/ftc-APP-Abhi/issues")!

    /// Canonical FIRST team profile shown from the team workspace.
    static func firstTeamURL(_ number: Int) -> URL? {
        URL(string: "https://ftc-events.firstinspires.org/team/\(number)")
    }

    /// Host that serves the optional on-device language model download. The
    /// disclosure names this host because the app contacts it only to download
    /// model weights, not to send prompts or personal data.
    static let modelDownloadOrigin = "huggingface.co"
}
