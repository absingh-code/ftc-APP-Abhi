import SwiftUI

/// Dedicated tab for rulebook and strategy questions via Gemini.
/// Native list/chat layout only.
struct AssistantTabView: View {
    @State private var question = ""
    @State private var history: [GeminiService.Message] = []
    @State private var showKeySheet = false
    @State private var keyDraft = ""
    private let gemini = GeminiService.shared

    private let suggestions = [
        "What is the max size of the robot?",
        "How many points is a sample in the net zone?",
        "Can we touch the opposing alliance's samples?",
        "What are the autonomous period rules?"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if gemini.apiKey.isEmpty {
                    ContentUnavailableView {
                        Label {
                            Text("API key needed")
                        } icon: {
                            Image(systemName: "sparkles")
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.42, green: 0.45, blue: 0.98),
                                            Color(red: 0.72, green: 0.35, blue: 0.95),
                                            Color(red: 0.95, green: 0.45, blue: 0.55)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    } description: {
                        Text("Add a Gemini API key to use the rulebook assistant.")
                    }
                    Button("Add API key") {
                        showKeySheet = true
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.bottom, 24)
                } else {
                    if let error = gemini.lastError {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .padding(8)
                            .frame(maxWidth: .infinity)
                            .background(Color(.secondarySystemBackground))
                    }

                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 12) {
                                if history.isEmpty {
                                    HStack(spacing: 8) {
                                        Image(systemName: "sparkles")
                                            .foregroundStyle(
                                                LinearGradient(
                                                    colors: [
                                                        Color(red: 0.42, green: 0.45, blue: 0.98),
                                                        Color(red: 0.72, green: 0.35, blue: 0.95)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                        Text("Ask Gemini about the game manual or strategy.")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 8)

                                    ForEach(suggestions, id: \.self) { s in
                                        Button {
                                            question = s
                                            Task { await send() }
                                        } label: {
                                            Text(s)
                                                .font(.subheadline)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .padding(12)
                                                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }

                                ForEach(history) { msg in
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 4) {
                                            if msg.role != "user" {
                                                Image(systemName: "sparkles")
                                                    .font(.caption2)
                                                    .foregroundStyle(
                                                        LinearGradient(
                                                            colors: [
                                                                Color(red: 0.42, green: 0.45, blue: 0.98),
                                                                Color(red: 0.72, green: 0.35, blue: 0.95)
                                                            ],
                                                            startPoint: .leading,
                                                            endPoint: .trailing
                                                        )
                                                    )
                                            }
                                            Text(msg.role == "user" ? "You" : "Gemini")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Text(msg.text)
                                            .font(.body)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .id(msg.id)
                                }

                                if gemini.isLoading {
                                    HStack(spacing: 8) {
                                        ProgressView()
                                        Text("Gemini is thinking…")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                }
                            }
                            .padding()
                        }
                        .onChange(of: history.count) { _, _ in
                            if let last = history.last {
                                withAnimation {
                                    proxy.scrollTo(last.id, anchor: .bottom)
                                }
                            }
                        }
                    }

                    HStack(spacing: 8) {
                        TextField("Ask about rules or strategy", text: $question, axis: .vertical)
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
            }
            .navigationTitle("Gemini")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        keyDraft = gemini.apiKey
                        showKeySheet = true
                    } label: {
                        Image(systemName: "key")
                    }
                }
            }
            .sheet(isPresented: $showKeySheet) {
                NavigationStack {
                    Form {
                        Section {
                            SecureField("Gemini API key", text: $keyDraft)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        } footer: {
                            Text("Get a key from aistudio.google.com/apikey. It stays on this device.")
                        }
                    }
                    .navigationTitle("API key")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showKeySheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                gemini.apiKey = keyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                                showKeySheet = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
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
