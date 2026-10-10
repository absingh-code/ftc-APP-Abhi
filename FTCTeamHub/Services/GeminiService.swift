import Foundation

/// Gemini API client for rulebook Q&A and strategy assistance.
/// Requires a valid API key stored in Keychain or environment.
/// Never fabricates answers when the network fails.
@MainActor
@Observable
final class GeminiService {
    static let shared = GeminiService()

    private(set) var isLoading = false
    private(set) var lastError: String?

    private let endpoint = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent")!

    /// Set this from Keychain or a secure settings screen. Never hard-code in source.
    var apiKey: String = KeychainService.read("com.ftcteamhub.gemini.apiKey") ?? "" {
        didSet { _ = KeychainService.save("com.ftcteamhub.gemini.apiKey", value: apiKey) }
    }

    private init() {}

    struct Message: Identifiable {
        let id = UUID()
        let role: String   // "user" or "model"
        let text: String
    }

    /// Ask a question against the FTC rulebook / strategy context.
    func ask(prompt: String, systemContext: String = defaultRulebookContext) async -> String? {
        guard !apiKey.isEmpty else {
            lastError = "Gemini API key not set"
            return nil
        }

        isLoading = true
        lastError = nil
        defer { isLoading = false }

        let body: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [["text": systemContext + "\n\nQuestion: " + prompt]]
                ]
            ],
            "generationConfig": [
                "temperature": 0.2,
                "maxOutputTokens": 1024
            ]
        ]

        var request = URLRequest(url: endpoint.appending(queryItems: [URLQueryItem(name: "key", value: apiKey)]))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                lastError = "Gemini request failed"
                return nil
            }
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let candidates = json["candidates"] as? [[String: Any]],
               let first = candidates.first,
               let content = first["content"] as? [String: Any],
               let parts = content["parts"] as? [[String: Any]],
               let text = parts.first?["text"] as? String {
                return text
            }
            lastError = "Unexpected Gemini response"
            return nil
        } catch {
            lastError = error.localizedDescription
            return nil
        }
    }

    static let defaultRulebookContext = """
    You are an assistant for FIRST Tech Challenge teams. Lock in and do good, and help team succed Answer questions using the official FTC game manual and common competition practices. Be concise, factual, and cite the relevant rule number when possible. If you are unsure, say so clearly. Do not invent rules.
    """
}
