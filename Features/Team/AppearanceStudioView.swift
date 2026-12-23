import SwiftUI

/// Personalization studio: surface mode, accent color and clock format, with a
/// live preview card. Choices persist through `@AppStorage` and apply to every
/// screen immediately (the accent tokens are computed from the stored choice).
struct AppearanceStudioView: View {
    @AppStorage("appearance") private var appearance = Appearance.dark.rawValue
    @AppStorage("accentChoice") private var accentChoice = AccentChoice.mono.rawValue
    @AppStorage("clock24Hour") private var clock24Hour = false

    private var accent: AccentChoice { AccentChoice(rawValue: accentChoice) ?? .mono }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.xxxl) {
                StudioPreview(appearance: appearance, accent: accent, clock24Hour: clock24Hour)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Live preview")
                    .accessibilityIdentifier("studio-preview")

                section(title: "Surface", detail: surfaceDetail) {
                    HubSegmentedPill(
                        options: Appearance.allCases.map { HubSegment(value: $0.rawValue, title: $0.rawValue) },
                        selection: $appearance
                    )
                }

                section(title: "Accent", detail: "\(accent.detail). Themes buttons, links and selected states. Button text keeps contrast.") {
                    HStack(spacing: DS.Spacing.sm) {
                        ForEach(AccentChoice.allCases) { choice in
                            swatch(choice)
                        }
                    }
                }

                section(title: "Clock", detail: "Used by the next-match clock and match day brief.") {
                    HubSegmentedPill(
                        options: [
                            HubSegment(value: false, title: "12-hour"),
                            HubSegment(value: true, title: "24-hour"),
                        ],
                        selection: $clock24Hour
                    )
                }
            }
            .padding(.horizontal, DS.Spacing.xl)
            .padding(.top, DS.Spacing.lg)
            .padding(.bottom, DS.Spacing.xxxl)
            .frame(maxWidth: 560, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(DS.Color.background)
        .floatingTabBarClearance()
        .navigationTitle("Appearance")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var surfaceDetail: String {
        switch Appearance(rawValue: appearance) ?? .dark {
        case .light: "Alabaster canvas, white cards and obsidian ink."
        case .dark: "Obsidian canvas, graphite cards and chalk ink."
        case .system: "Follows the device appearance."
        }
    }

    private func section<Content: View>(title: String, detail: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            ConsoleEyebrow(text: title)
            content()
            Text(detail)
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func swatch(_ choice: AccentChoice) -> some View {
        let selected = choice == accent
        return Button {
            accentChoice = choice.rawValue
        } label: {
            VStack(spacing: DS.Spacing.sm) {
                ZStack {
                    if selected {
                        Circle()
                            .strokeBorder(DS.Color.ink, lineWidth: 2)
                            .frame(width: 54, height: 54)
                    }
                    Circle()
                        .fill(choice.swatchFill)
                        .frame(width: 40, height: 40)
                        .overlay { Circle().strokeBorder(DS.Color.hairline, lineWidth: 1) }
                    if selected {
                        Image(systemName: "checkmark")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(choice.swatchInk)
                    }
                }
                .frame(width: 56, height: 56)
                Text(choice.title)
                    .font(.caption2.weight(selected ? .semibold : .regular))
                    .foregroundStyle(selected ? DS.Color.ink : DS.Color.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 88)
            .contentShape(Rectangle())
        }
        .buttonStyle(HubPressStyle())
        .accessibilityLabel(choice.title)
        .accessibilityHint(choice.detail)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }
}

/// A small real-data mock of the Home match card rendered with the selected
/// surface, accent and clock choices.
private struct StudioPreview: View {
    let appearance: String
    let accent: AccentChoice
    let clock24Hour: Bool
    @Environment(\.colorScheme) private var systemScheme

    private var dark: Bool {
        switch Appearance(rawValue: appearance) ?? .dark {
        case .light: false
        case .dark: true
        case .system: systemScheme == .dark
        }
    }

    var body: some View {
        let background = DS.Color.opaque(dark ? 0x07070A : 0xF5F5F7)
        let card = DS.Color.opaque(dark ? 0x111114 : 0xFFFFFF)
        let ink = DS.Color.opaque(dark ? 0xF5F5F7 : 0x0B0B0F)
        let muted = DS.Color.opaque(dark ? 0x9A9AA4 : 0x6E6E78)
        let line = DS.Color.opaque(dark ? 0x24242B : 0xE3E3E8)
        let fill = DS.Color.opaque(dark ? accent.actionDark : accent.actionLight)
        let onFill = DS.Color.opaque(dark ? accent.onActionDark : accent.onActionLight)

        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            HStack(spacing: DS.Spacing.sm) {
                HubMark().fill(ink).frame(width: 26, height: 26)
                Text("Team Hub").font(.headline.weight(.semibold)).foregroundStyle(ink)
                Spacer(minLength: 0)
                Text("LIVE PREVIEW")
                    .font(.caption2.weight(.semibold))
                    .tracking(1.1)
                    .foregroundStyle(muted)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("NEXT MATCH")
                    .font(.caption2.weight(.semibold))
                    .tracking(1.1)
                    .foregroundStyle(muted)
                Text("Qualification 12")
                    .font(.title3.weight(.bold))
                    .tracking(-0.4)
                    .foregroundStyle(ink)
                Text(clock24Hour ? "14:30" : "2:30 PM")
                    .font(.system(size: 46, weight: .bold))
                    .fontWidth(.compressed)
                    .monospacedDigit()
                    .foregroundStyle(ink)
            }
            HStack(spacing: DS.Spacing.sm) {
                Text("Open Match")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(onFill)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(fill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text("Team Chat")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ink)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(line, lineWidth: 1)
                    }
            }
        }
        .padding(DS.Spacing.xl)
        .background(background, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(line, lineWidth: 1)
        }
    }
}
