import SwiftUI
import UIKit

/// The design system for Team Hub 2.0.
///
/// Light mode is "Editorial Stone & Alabaster": a soft matte stone canvas,
/// crisp white modular cards, obsidian ink, muted slate labels and 1px
/// hairlines. Dark mode is "Tactile Obsidian": deep matte charcoal, raised
/// graphite surfaces and crisp monochrome contrast. Accent colors theme
/// primary actions, links and selection without breaking text contrast.
enum DS {
    enum Color {
        // Core surfaces
        static let background = adaptive(0xF4F4F5, 0x0A0A0C)
        static let canvas = adaptive(0xF4F4F5, 0x0A0A0C)
        static let surface = adaptive(0xFFFFFF, 0x141416)
        static let raised = adaptive(0xECECEF, 0x1D1D20)
        static let stroke = adaptive(0xE4E4E7, 0x27272A)
        static let hairline = adaptive(0xE4E4E7, 0x27272A)
        static let detail = adaptive(0x71717A, 0xA1A1AA)
        static let muted = adaptive(0x71717A, 0xA1A1AA)
        static let ink = adaptive(0x09090B, 0xF4F4F5)
        static let labelPrimary = SwiftUI.Color.primary
        static let labelSecondary = SwiftUI.Color.secondary
        static let labelTertiary = SwiftUI.Color.secondary

        // Accent-driven tokens. These are computed so a change in the stored
        // accent choice re-themes every screen on the next render.
        static var action: SwiftUI.Color {
            adaptive(AccentChoice.selected.actionLight, AccentChoice.selected.actionDark)
        }
        static var onAction: SwiftUI.Color {
            adaptive(AccentChoice.selected.onActionLight, AccentChoice.selected.onActionDark)
        }
        static var accent: SwiftUI.Color {
            adaptive(AccentChoice.selected.accentLight, AccentChoice.selected.accentDark)
        }

        // Semantic status tones
        static let ready = adaptive(0x047857, 0x34D399)
        static let signal = adaptive(0xC2410C, 0xFB923C)
        static let mint = adaptive(0x047857, 0x34D399)
        static let allianceRed = adaptive(0xB91C1C, 0xFF6B63)
        static let allianceBlue = adaptive(0x1D4ED8, 0x7CB4FF)

        static func adaptive(_ light: UInt32, _ dark: UInt32) -> SwiftUI.Color {
            SwiftUI.Color(uiColor: UIColor { traits in
                let value = traits.userInterfaceStyle == .dark ? dark : light
                return UIColor(red: CGFloat((value >> 16) & 255) / 255,
                               green: CGFloat((value >> 8) & 255) / 255,
                               blue: CGFloat(value & 255) / 255, alpha: 1)
            })
        }

        /// A fixed color that does not change with the color scheme. Used by the
        /// appearance preview and swatches.
        static func opaque(_ value: UInt32) -> SwiftUI.Color {
            SwiftUI.Color(red: CGFloat((value >> 16) & 255) / 255,
                          green: CGFloat((value >> 8) & 255) / 255,
                          blue: CGFloat(value & 255) / 255)
        }
    }

    enum Font {
        static let display = SwiftUI.Font.largeTitle.weight(.bold)
        static let title = SwiftUI.Font.title2.weight(.semibold)
        static let headline = SwiftUI.Font.headline
        static let body = SwiftUI.Font.body
        static let label = SwiftUI.Font.subheadline.weight(.medium)
        static let caption = SwiftUI.Font.footnote
        static let number = SwiftUI.Font.title3.weight(.semibold).monospacedDigit()
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
        static let xxxl: CGFloat = 32
    }

    enum Radius {
        static let control: CGFloat = 14
        static let row: CGFloat = 22
    }

    enum Control {
        static let minimum: CGFloat = 44
        static let teamMark: CGFloat = 48
        static let editorial: CGFloat = 52
        static let field: CGFloat = 52
    }
}

// MARK: - Accent choices

/// Curated, high-contrast accent colors. Each case defines a button fill, the
/// text color on that fill, and a readable tint for links and icons.
enum AccentChoice: String, CaseIterable, Identifiable {
    case signal, cobalt, emerald, mono

    static let storageKey = "accentChoice"

    var id: Self { self }

    var title: String {
        switch self {
        case .signal: "Signal"
        case .cobalt: "Cobalt"
        case .emerald: "Emerald"
        case .mono: "Obsidian"
        }
    }

    var detail: String {
        switch self {
        case .signal: "Signal Orange #F26419"
        case .cobalt: "Electric Cobalt #2563EB"
        case .emerald: "Emerald"
        case .mono: "Obsidian / Chalk"
        }
    }

    /// Button fill and text color per appearance.
    var actionLight: UInt32 {
        switch self {
        case .signal: 0xF26419
        case .cobalt: 0x2563EB
        case .emerald: 0x047857
        case .mono: 0x09090B
        }
    }
    var actionDark: UInt32 {
        switch self {
        case .signal: 0xF26419
        case .cobalt: 0x2563EB
        case .emerald: 0x34D399
        case .mono: 0xF4F4F5
        }
    }
    var onActionLight: UInt32 {
        switch self {
        case .signal: 0x09090B
        case .cobalt, .emerald: 0xFFFFFF
        case .mono: 0xFFFFFF
        }
    }
    var onActionDark: UInt32 {
        switch self {
        case .signal, .emerald, .mono: 0x09090B
        case .cobalt: 0xFFFFFF
        }
    }

    /// Tint for links, icon accents and focus rings per appearance.
    var accentLight: UInt32 {
        switch self {
        case .signal: 0xC2410C
        case .cobalt: 0x1D4ED8
        case .emerald: 0x047857
        case .mono: 0x09090B
        }
    }
    var accentDark: UInt32 {
        switch self {
        case .signal: 0xFB7C3C
        case .cobalt: 0x60A5FA
        case .emerald: 0x34D399
        case .mono: 0xF4F4F5
        }
    }

    var swatchFill: SwiftUI.Color { DS.Color.opaque(actionLight) }
    var swatchInk: SwiftUI.Color { DS.Color.opaque(onActionLight) }

    static var selected: AccentChoice {
        guard let raw = UserDefaults.standard.string(forKey: storageKey),
              let choice = AccentChoice(rawValue: raw) else { return .signal }
        return choice
    }
}

// MARK: - Brand mark

/// The Team Hub mark: two chamfered obsidian pillars joined by a rising beam.
/// It reads as an architectural "H" for Hub and as a step upward for progress.
/// Pure geometry so it scales cleanly from a 16-point icon to a hero mark.
struct HubMark: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let originX = rect.midX - side / 2
        let originY = rect.midY - side / 2
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: originX + x * side / 64, y: originY + y * side / 64)
        }
        func polygon(_ points: [(CGFloat, CGFloat)]) -> Path {
            var path = Path()
            guard let first = points.first else { return path }
            path.move(to: point(first.0, first.1))
            for item in points.dropFirst() { path.addLine(to: point(item.0, item.1)) }
            path.closeSubpath()
            return path
        }
        var mark = Path()
        // Left pillar with a chamfered top-left corner.
        mark.addPath(polygon([(8, 17), (16, 9), (22, 9), (22, 55), (8, 55)]))
        // Right pillar with a chamfered bottom-right corner.
        mark.addPath(polygon([(42, 9), (56, 9), (56, 47), (48, 55), (42, 55)]))
        // Rising bridge: the crossbar of the H climbs left to right.
        mark.addPath(polygon([(22, 31), (42, 17), (42, 33), (22, 47)]))
        return mark
    }
}

/// Adaptive monochrome brand mark drawn with `currentColor`-style ink.
struct HubMarkView: View {
    var size: CGFloat = 28
    var color: Color = DS.Color.ink

    var body: some View {
        HubMark()
            .fill(color)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Vector Google "G" used by the Google sign-in button so that button follows
/// the editorial button system instead of a stock SDK rectangle.
struct GoogleGlyph: View {
    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let width = side * 0.2
            let radius = (side - width) / 2
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            ZStack {
                arc(center: center, radius: radius, from: 216, to: 312, width: width, color: DS.Color.opaque(0xEA4335))
                arc(center: center, radius: radius, from: 322, to: 44, width: width, color: DS.Color.opaque(0x4285F4))
                arc(center: center, radius: radius, from: 50, to: 130, width: width, color: DS.Color.opaque(0x34A853))
                arc(center: center, radius: radius, from: 136, to: 210, width: width, color: DS.Color.opaque(0xFBBC05))
                Path { path in
                    path.addRect(CGRect(x: center.x - width * 0.1,
                                        y: center.y - width / 2,
                                        width: radius + width / 2 + width * 0.1,
                                        height: width))
                }
                .fill(DS.Color.opaque(0x4285F4))
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func arc(center: CGPoint, radius: CGFloat, from: Double, to: Double,
                     width: CGFloat, color: Color) -> some View {
        Path { path in
            path.addArc(center: center, radius: radius,
                        startAngle: .degrees(from), endAngle: .degrees(to), clockwise: false)
        }
        .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .butt))
    }
}

/// Shared Google sign-in label: vector G plus text, used by design-system buttons.
struct GoogleButtonLabel: View {
    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            GoogleGlyph()
                .frame(width: 18, height: 18)
                .accessibilityHidden(true)
            Text("Sign in with Google")
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Surfaces and buttons

struct HubSurface: ViewModifier {
    var raised = false

    func body(content: Content) -> some View {
        content.padding(DS.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(raised ? DS.Color.raised : DS.Color.surface,
                        in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }
}

struct HubHairline: View {
    var body: some View {
        Rectangle()
            .fill(DS.Color.hairline)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

/// Tactile press feedback used by custom tappable surfaces.
struct HubPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion || !configuration.isPressed ? 1 : 0.97)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

struct HubPrimaryAction: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: DS.Control.editorial)
            .padding(.horizontal, DS.Spacing.lg)
            .foregroundStyle(DS.Color.onAction)
            .background(DS.Color.action.opacity(configuration.isPressed ? 0.86 : 1),
                        in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
            .scaleEffect(reduceMotion || !configuration.isPressed ? 1 : 0.97)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

struct HubSecondaryAction: ButtonStyle {
    var minHeight: CGFloat = DS.Control.minimum
    var font: SwiftUI.Font = .subheadline.weight(.semibold)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(font)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .padding(.horizontal, DS.Spacing.lg)
            .foregroundStyle(DS.Color.ink)
            .background(configuration.isPressed ? DS.Color.raised : DS.Color.surface,
                        in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .scaleEffect(reduceMotion || !configuration.isPressed ? 1 : 0.97)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Segmented pill

struct HubSegment<Value: Hashable>: Identifiable {
    let value: Value
    let title: String
    var id: Value { value }
}

/// Hardware-inspired segmented pill. The selected segment slides on a matte
/// track with a crisp hairline; selection is expressed with weight, not color.
struct HubSegmentedPill<Value: Hashable>: View {
    let options: [HubSegment<Value>]
    @Binding var selection: Value
    @Namespace private var namespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options) { option in
                let selected = option.value == selection
                Button {
                    guard !selected else { return }
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { selection = option.value }
                } label: {
                    Text(option.title)
                        .font(.subheadline.weight(selected ? .semibold : .medium))
                        .foregroundStyle(selected ? DS.Color.ink : DS.Color.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background {
                            if selected {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(DS.Color.surface)
                                    .matchedGeometryEffect(id: "hub-segment", in: namespace)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                                            .strokeBorder(DS.Color.hairline, lineWidth: 1)
                                    }
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? [.isSelected] : [])
            }
        }
        .padding(4)
        .background(DS.Color.raised, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
    }
}

// MARK: - Copy pill and toast

/// One-tap copy pill that morphs into a "Copied ✓" confirmation.
struct HubCopyPill: View {
    let text: String
    var label: String = "Copy code"
    @State private var copied = false
    @State private var resetTask: Task<Void, Never>?

    var body: some View {
        Button {
            UIPasteboard.general.string = text
            withAnimation(.easeOut(duration: 0.2)) { copied = true }
            resetTask?.cancel()
            resetTask = Task { @MainActor in
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.2)) { copied = false }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                    .font(.caption.weight(.bold))
                    .accessibilityHidden(true)
                Text(copied ? "Copied ✓" : label)
                    .font(.footnote.weight(.semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(copied ? DS.Color.action : DS.Color.ink)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(copied ? DS.Color.action.opacity(0.12) : DS.Color.raised, in: Capsule())
            .overlay { Capsule().strokeBorder(DS.Color.hairline, lineWidth: 1) }
            .contentShape(Capsule())
        }
        .buttonStyle(HubPressStyle())
        .sensoryFeedback(.success, trigger: copied) { _, newValue in newValue }
        .accessibilityLabel(copied ? "Copied" : label)
        .onDisappear { resetTask?.cancel() }
    }
}

/// Non-intrusive confirmation banner that appears at the top of a screen.
struct HubToast: View {
    let message: String
    var icon: String = "checkmark.circle.fill"

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DS.Color.action)
                .accessibilityHidden(true)
            Text(message)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(DS.Color.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, DS.Spacing.lg)
        .padding(.vertical, DS.Spacing.md)
        .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                .strokeBorder(DS.Color.hairline, lineWidth: 1)
        }
        .padding(.horizontal, DS.Spacing.xl)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isStaticText)
    }
}

// MARK: - Existing shared components

struct TeamIdentity: View {
    let name: String
    let number: Int?

    private var monogram: String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        return String(letters).uppercased()
    }

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            Group {
                if number == 36611 || number == nil {
                    HubMarkView(size: 28)
                } else {
                    Text(monogram.isEmpty ? "#" : monogram)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(DS.Color.ink)
                        .monospacedDigit()
                }
            }
            .frame(width: DS.Control.teamMark, height: DS.Control.teamMark)
            .background(DS.Color.raised, in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(DS.Color.ink)
                    .lineLimit(2)
                if let number {
                    Text("FTC #\(String(number))")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(DS.Color.muted)
                } else {
                    Text("Private team workspace")
                        .font(.subheadline)
                        .foregroundStyle(DS.Color.muted)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct StatusLabel: View {
    let title: String
    let icon: String
    var color: Color = .secondary

    var body: some View {
        Label(title, systemImage: icon)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, DS.Spacing.sm)
            .padding(.vertical, DS.Spacing.xs)
            .overlay { Capsule().strokeBorder(color.opacity(0.4), lineWidth: 1) }
    }
}

struct DataNotice: View {
    let title: String
    let detail: String
    let icon: String
    var retry: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Label(title, systemImage: icon).font(.headline).foregroundStyle(DS.Color.ink)
            Text(detail).font(.footnote).foregroundStyle(DS.Color.muted)
            if let retry {
                Button("Retry", action: retry).buttonStyle(.bordered)
            }
        }
        .padding(.vertical, DS.Spacing.xs)
    }
}

struct FormSaveError: View {
    let message: String?

    var body: some View {
        if let message {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: "exclamationmark.circle")
                    .font(.footnote.weight(.semibold))
                    .accessibilityHidden(true)
                Text(message)
                    .font(.footnote.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(DS.Color.allianceRed)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.updatesFrequently)
        }
    }
}

extension View {
    /// Leaves room for the iOS 26 floating tab bar so the last row can scroll
    /// fully above it. Older iOS versions already inset tab content correctly.
    @ViewBuilder
    func floatingTabBarClearance() -> some View {
        if #available(iOS 26.0, *) {
            safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear
                    .frame(height: DS.Control.minimum + DS.Spacing.xxxl)
                    .accessibilityHidden(true)
            }
        } else {
            self
        }
    }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
