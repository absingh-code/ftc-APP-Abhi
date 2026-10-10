import Foundation

/// Gemini API client for rulebook Q&A and strategy assistance.
/// Uses a Google AI Studio key (NOT the Firebase API key from GoogleService-Info.plist).
@MainActor
@Observable
final class GeminiService {
    static let shared = GeminiService()

    private(set) var isLoading = false
    private(set) var lastError: String?

    /// Prefer a stable, widely available Flash model. Fallback list is tried in order.
    private let modelCandidates = [
        "gemini-2.5-flash",
        "gemini-2.0-flash",
        "gemini-flash-latest"
    ]

    /// Google AI Studio key only — never the Firebase plist key.
    var apiKey: String = KeychainService.read("com.ftcteamhub.gemini.apiKey") ?? "" {
        didSet {
            let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed != apiKey { apiKey = trimmed; return }
            _ = KeychainService.save("com.ftcteamhub.gemini.apiKey", value: apiKey)
        }
    }

    private init() {}

    struct Message: Identifiable {
        let id = UUID()
        let role: String   // "user" or "model"
        let text: String
    }

    func ask(prompt: String, systemContext: String = defaultRulebookContext) async -> String? {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            lastError = "Gemini API key not set. Use a key from aistudio.google.com/apikey (not the Firebase key)."
            return nil
        }

        // Common mistake: pasting the Firebase iOS API key from GoogleService-Info.plist
        if key.hasPrefix("AIza") && key.count < 45 {
            // Still allow AIza keys from AI Studio; only warn via error if request fails.
        }

        isLoading = true
        lastError = nil
        defer { isLoading = false }

        let userText = systemContext + "\n\nQuestion: " + prompt
        let body: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [["text": userText]]
                ]
            ],
            "generationConfig": [
                "temperature": 0.2,
                "maxOutputTokens": 1024
            ]
        ]

        guard let bodyData = try? JSONSerialization.data(withJSONObject: body) else {
            lastError = "Could not build Gemini request."
            return nil
        }

        var lastFailure = "Gemini request failed"

        for model in modelCandidates {
            guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent") else {
                continue
            }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.timeoutInterval = 45
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            // Preferred auth header for Gemini API (query ?key= still works for many keys).
            request.setValue(key, forHTTPHeaderField: "x-goog-api-key")
            request.httpBody = bodyData

            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                let status = (response as? HTTPURLResponse)?.statusCode ?? -1

                if (200..<300).contains(status) {
                    if let text = Self.extractText(from: data) {
                        return text
                    }
                    lastFailure = Self.friendlyError(from: data, status: status)
                        ?? "Unexpected Gemini response (no text)."
                    continue
                }

                lastFailure = Self.friendlyError(from: data, status: status)
                    ?? "Gemini HTTP \(status)"

                // 404 on model name → try next candidate
                if status == 404 { continue }
                // Auth / billing issues won't be fixed by another model name
                if status == 400 || status == 401 || status == 403 {
                    lastError = lastFailure
                    return nil
                }
            } catch {
                lastFailure = error.localizedDescription
            }
        }

        lastError = lastFailure
        return nil
    }

    private static func extractText(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }

        if let candidates = json["candidates"] as? [[String: Any]],
           let first = candidates.first,
           let content = first["content"] as? [String: Any],
           let parts = content["parts"] as? [[String: Any]] {
            let texts = parts.compactMap { $0["text"] as? String }
            if !texts.isEmpty { return texts.joined() }
        }

        // Blocked by safety filters
        if let candidates = json["candidates"] as? [[String: Any]],
           let first = candidates.first,
           let finish = first["finishReason"] as? String,
           finish != "STOP" {
            return nil
        }

        return nil
    }

    private static func friendlyError(from data: Data, status: Int) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let error = json["error"] as? [String: Any] else {
            return status > 0 ? "Gemini HTTP \(status)" : nil
        }
        let message = (error["message"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let code = error["status"] as? String ?? ""

        if message.localizedCaseInsensitiveContains("API key not valid")
            || message.localizedCaseInsensitiveContains("API_KEY_INVALID") {
            return "API key not valid. Create a key at aistudio.google.com/apikey (not the Firebase key in GoogleService-Info.plist)."
        }
        if message.localizedCaseInsensitiveContains("denied") || status == 403 {
            return "Gemini permission denied (403). In AI Studio, create a new key, ensure the project is not blocked, and try again."
        }
        if status == 429 {
            return "Gemini rate limit hit. Wait a minute and try again."
        }
        if status == 404 {
            return "Model not found. App will try another model."
        }
        if !message.isEmpty {
            return "Gemini: \(message)"
        }
        if !code.isEmpty {
            return "Gemini \(code) (HTTP \(status))"
        }
        return "Gemini HTTP \(status)"
    }

    static let defaultRulebookContext = """
    You are an assistant for FIRST Tech Challenge teams. Answer questions using the official FTC game manual and common competition practices. Be concise, factual, and cite the relevant rule number when possible. If you are unsure, say so clearly. Do not invent rules.
    """
}
