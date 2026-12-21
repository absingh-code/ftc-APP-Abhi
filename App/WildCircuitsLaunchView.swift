import SwiftUI

/// Static brand screen: the vector mark and app name with no entrance
/// animation or delay. It stays off in normal launch.
struct WildCircuitsLaunchView: View {
    var body: some View {
        ZStack {
            DS.Color.background.ignoresSafeArea()
            VStack(spacing: DS.Spacing.xl) {
                HubMarkView(size: 84)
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
            .padding(DS.Spacing.xxl)
        }
        .accessibilityElement(children: .combine)
    }
}
