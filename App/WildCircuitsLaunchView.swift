import SwiftUI

struct WildCircuitsLaunchView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false
    var body: some View {
        ZStack {
            DS.Color.background.ignoresSafeArea()
            VStack(spacing: 20) {
                Image("TeamHubMark").resizable().scaledToFit()
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .scaleEffect(revealed ? 1 : 0.96)
                VStack(spacing: 6) {
                    Text("Team Hub").font(.largeTitle.weight(.bold)).tracking(-0.8)
                    Text("FTC team workspace").font(.subheadline).foregroundStyle(DS.Color.detail)
                }
            }
            .opacity(revealed ? 1 : 0)
            .padding(24)
        }
        .accessibilityElement(children: .combine)
        .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.45)) { revealed = true } }
    }
}
