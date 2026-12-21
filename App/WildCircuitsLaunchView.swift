import SwiftUI

struct WildCircuitsLaunchView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false

    var body: some View {
        ZStack {
            DS.Color.background.ignoresSafeArea()
            VStack(spacing: DS.Spacing.xl) {
                HubMarkView(size: 84)
                    .scaleEffect(revealed ? 1 : 0.94)
                VStack(spacing: 6) {
                    Text("Team Hub")
                        .font(.largeTitle.weight(.bold))
                        .tracking(-1.2)
                        .foregroundStyle(DS.Color.ink)
                    Text("FTC team workspace")
                        .font(.subheadline)
                        .foregroundStyle(DS.Color.muted)
                }
            }
            .opacity(revealed ? 1 : 0)
            .padding(DS.Spacing.xxl)
        }
        .accessibilityElement(children: .combine)
        .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.45)) { revealed = true } }
    }
}
