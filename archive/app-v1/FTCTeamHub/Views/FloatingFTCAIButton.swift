import SwiftUI

/// Floating “FTC AI” control that stays on every main tab.
struct FloatingFTCAIButton: View {
    @Binding var isPresented: Bool

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            isPresented = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .semibold))
                Text("FTC AI")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.35, green: 0.40, blue: 0.98),
                                Color(red: 0.70, green: 0.30, blue: 0.95),
                                Color(red: 0.95, green: 0.40, blue: 0.55)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.purple.opacity(0.35), radius: 10, y: 4)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open FTC AI assistant")
    }
}

struct FTCAISheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            AssistantTabView()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { dismiss() }
                    }
                }
        }
    }
}
