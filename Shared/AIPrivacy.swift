import Foundation

/// Owns AI disclosure consent keys and local AI answer reports. Consent and
/// reports are scoped by Firebase UID so one account on a shared device never
/// inherits another account's consent or loses another account's reports when
/// the first account is deleted.
enum AIPrivacy {
    static let disclosureVersion = 1
    static let legacyReportsKey = "aiOutputReports"

    static func consentKey(uid: String) -> String {
        "aiDataDisclosureAccepted.v\(disclosureVersion).\(scope(uid))"
    }

    static func reportsKey(uid: String) -> String {
        "aiOutputReports.v\(disclosureVersion).\(scope(uid))"
    }

    private static func scope(_ uid: String) -> String {
        uid.isEmpty ? "unknown" : uid
    }

    static func isAccepted(uid: String) -> Bool {
        UserDefaults.standard.bool(forKey: consentKey(uid: uid))
    }

    static func accept(uid: String) {
        UserDefaults.standard.set(true, forKey: consentKey(uid: uid))
    }

    /// Removes this account's consent and reports. Other accounts' keys remain.
    static func clear(uid: String) {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: consentKey(uid: uid))
        defaults.removeObject(forKey: reportsKey(uid: uid))
        // Remove the pre-versioning global key written by earlier builds.
        defaults.removeObject(forKey: legacyReportsKey)
    }
}

/// Local, on-device record of a flagged AI answer. No report text is sent to a
/// server. Reports are deleted with the account's local data.
struct AIOutputReport: Codable, Identifiable {
    let id: UUID
    let surface: String
    let reason: String
    let excerpt: String
    let date: Date
}

enum AIOutputReportStore {
    private static let limit = 100

    @MainActor
    static func record(uid: String, surface: String, reason: String, excerpt: String) {
        var reports = load(uid: uid)
        reports.append(AIOutputReport(id: UUID(), surface: surface, reason: reason,
                                      excerpt: String(excerpt.prefix(500)), date: .now))
        if reports.count > limit { reports = Array(reports.suffix(limit)) }
        if let data = try? JSONEncoder().encode(reports) {
            UserDefaults.standard.set(data, forKey: AIPrivacy.reportsKey(uid: uid))
        }
    }

    @MainActor
    static func load(uid: String) -> [AIOutputReport] {
        guard let data = UserDefaults.standard.data(forKey: AIPrivacy.reportsKey(uid: uid)),
              let reports = try? JSONDecoder().decode([AIOutputReport].self, from: data) else { return [] }
        return reports
    }
}
