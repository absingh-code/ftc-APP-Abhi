import Foundation

/// Gemini API client for rulebook Q&A.
/// Key must come from https://aistudio.google.com/apikey — NOT Firebase GoogleService-Info.plist.
@MainActor
@Observable
final class GeminiService {
    static let shared = GeminiService()

    private(set) var isLoading = false
    private(set) var lastError: String?

    private let modelCandidates = [
        "gemini-2.5-flash",
        "gemini-2.0-flash",
        "gemini-flash-latest"
    ]

    var apiKey: String = KeychainService.read("com.ftcteamhub.gemini.apiKey") ?? "" {
        didSet {
            let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed != apiKey {
                apiKey = trimmed
                return
            }
            _ = KeychainService.save("com.ftcteamhub.gemini.apiKey", value: apiKey)
        }
    }

    private init() {}

    struct Message: Identifiable {
        let id = UUID()
        let role: String
        let text: String
    }

    func ask(prompt: String, systemContext: String = defaultRulebookContext) async -> String? {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            lastError = "No Gemini key saved. Get one at aistudio.google.com/apikey (not the Firebase plist key)."
            return nil
        }

        isLoading = true
        lastError = nil
        defer { isLoading = false }

        let body: [String: Any] = [
            "contents": [[
                "role": "user",
                "parts": [["text": systemContext + "\n\nQuestion: " + prompt]]
            ]],
            "generationConfig": [
                "temperature": 0.2,
                "maxOutputTokens": 1024
            ]
        ]

        guard let bodyData = try? JSONSerialization.data(withJSONObject: body) else {
            lastError = "Could not encode Gemini request body."
            return nil
        }

        var failures: [String] = []

        for model in modelCandidates {
            // Try header auth first, then query-string auth (some keys prefer one or the other).
            for useQueryKey in [false, true] {
                let result = await send(
                    model: model,
                    key: key,
                    bodyData: bodyData,
                    useQueryKey: useQueryKey
                )
                switch result {
                case .success(let text):
                    return text
                case .failure(let message):
                    failures.append("\(model): \(message)")
                    // Hard auth failures: stop trying models
                    if message.contains("API key not valid")
                        || message.contains("PERMISSION_DENIED")
                        || message.contains("permission denied")
                        || message.contains("401")
                        || message.contains("403") {
                        lastError = message
                        return nil
                    }
                }
            }
        }

        lastError = failures.last ?? "Gemini call failed with no response body."
        return nil
    }

    private enum SendResult {
        case success(String)
        case failure(String)
    }

    private func send(model: String, key: String, bodyData: Data, useQueryKey: Bool) async -> SendResult {
        var components = URLComponents(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent")
        if useQueryKey {
            components?.queryItems = [URLQueryItem(name: "key", value: key)]
        }
        guard let url = components?.url else {
            return .failure("Bad URL for model \(model)")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 45
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !useQueryKey {
            request.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        }
        request.httpBody = bodyData

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            let bodyPreview = String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            if (200..<300).contains(status) {
                if let text = Self.extractText(from: data) {
                    return .success(text)
                }
                let detail = Self.parseErrorMessage(from: data) ?? String(bodyPreview.prefix(180))
                return .failure("HTTP \(status) but no text. \(detail)")
            }

            if let parsed = Self.parseErrorMessage(from: data) {
                return .failure("HTTP \(status): \(parsed)")
            }
            if !bodyPreview.isEmpty {
                return .failure("HTTP \(status): \(String(bodyPreview.prefix(200)))")
            }
            return .failure("HTTP \(status) (empty body)")
        } catch {
            return .failure("Network: \(error.localizedDescription)")
        }
    }

    private static func extractText(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let first = candidates.first,
              let content = first["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else {
            return nil
        }
        let texts = parts.compactMap { $0["text"] as? String }
        return texts.isEmpty ? nil : texts.joined()
    }

    private static func parseErrorMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let error = json["error"] as? [String: Any] else {
            return nil
        }
        let message = (error["message"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let status = error["status"] as? String ?? ""
        if message.localizedCaseInsensitiveContains("API key not valid") {
            return "API key not valid. Use a key from aistudio.google.com/apikey — not the Firebase key in GoogleService-Info.plist."
        }
        if !message.isEmpty { return message }
        if !status.isEmpty { return status }
        return nil
    }

    static let defaultRulebookContext = """
    You are an assistant for FIRST Tech Challenge teams. Answer questions using the official FTC game manual and common competition practices. Be concise, factual, and cite the relevant rule number when possible. If you are unsure, say so clearly. Do not invent rules.
    """
}
