import SwiftUI

/// Rulebook Q&A powered by Gemini. Native list + form only.
struct RulebookQAView: View {
    @State private var question = ""
    @State private var answer: String?
    @State private var history: [GeminiService.Message] = []
    private let gemini = GeminiService.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let error = gemini.lastError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(8)
                        .frame(maxWidth: .infinity)
                        .background(Color(.secondarySystemBackground))
                }

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(history) { msg in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(msg.role == "user" ? "You" : "Rulebook")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(msg.text)
                                    .font(.body)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        if gemini.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .padding()
                }

                HStack(spacing: 8) {
                    TextField("Ask a rulebook question", text: $question, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...4)
                    Button {
                        Task { await send() }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                    }
                    .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || gemini.isLoading)
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .navigationTitle("Rulebook Q&A")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func send() async {
        let q = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        history.append(.init(role: "user", text: q))
        question = ""
        if let reply = await gemini.ask(prompt: q) {
            history.append(.init(role: "model", text: reply))
        }
    }
}
