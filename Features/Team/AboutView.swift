import SwiftUI

/// About Team Hub, version details, legal links and full creator credit.
struct AboutTeamHubView: View {
    private var version: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
        return "\(short) (\(build))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.xl) {
                masthead
                creatorCard
                detailsCard
                legalCard
            }
            .padding(.horizontal, DS.Spacing.xl)
            .padding(.top, DS.Spacing.md)
            .padding(.bottom, DS.Spacing.xxxl)
            .frame(maxWidth: 560, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(DS.Color.background.ignoresSafeArea())
        .navigationTitle("About Team Hub")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var masthead: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack(alignment: .center, spacing: DS.Spacing.md) {
                HubMarkView(size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Team Hub")
                        .font(.system(.largeTitle, design: .default).weight(.bold))
                        .tracking(-1.2)
                        .foregroundStyle(DS.Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Version \(version)")
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(DS.Color.muted)
                }
            }
            Text("A private workspace for FIRST Tech Challenge teams: match day, scouting, engineering, chat and operations in one place.")
                .font(.subheadline)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var creatorCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            ConsoleEyebrow(text: "Created by")
            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                Text("Made and created by Aabheer Singh")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(DS.Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("about-credit")
                Text("FTC Team 36611 · Wild Circuits")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DS.Color.ink)
                Text("© 2026 Aabheer Singh. All rights reserved.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
            }
            HubHairline()
            Text("Team Hub was designed, built and is maintained by Aabheer Singh. Full credit for the app’s concept, design and development goes to Aabheer Singh.")
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .aboutCardStyle()
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            ConsoleEyebrow(text: "About the app")
            aboutRow(icon: "checkmark.seal",
                     text: "100% free. No subscriptions, in-app purchases, ads, analytics or tracking, and we do not sell your data.")
            aboutRow(icon: "info.circle",
                     text: "An independent project for FTC teams. Not affiliated with, sponsored by, or endorsed by FIRST.")
            aboutRow(icon: "lock",
                     text: "Delete your account in Settings at any time. Shared team records stay with your team.")
        }
        .aboutCardStyle()
    }

    private var legalCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            ConsoleEyebrow(text: "Legal & Support")
                .padding(.bottom, DS.Spacing.sm)
            LegalBrowserRow(title: "Privacy Policy", systemImage: "hand.raised", url: AppLinks.PRIVACY_POLICY_URL)
            HubHairline()
            LegalBrowserRow(title: "Terms of Use", systemImage: "doc.text", url: AppLinks.TERMS_URL)
            HubHairline()
            LegalBrowserRow(title: "Support / Contact Us", systemImage: "questionmark.circle", url: AppLinks.SUPPORT_URL)
        }
        .aboutCardStyle()
    }

    private func aboutRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: DS.Spacing.sm) {
            Image(systemName: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(DS.Color.accent)
                .frame(width: 20, alignment: .center)
                .accessibilityHidden(true)
            Text(text)
                .font(.footnote)
                .foregroundStyle(DS.Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private extension View {
    func aboutCardStyle() -> some View {
        self.padding(DS.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
            }
    }
}
