import SwiftUI

// The editorial layer used by Home, Hub and Operations. It keeps the system
// type ramp and native controls, but uses a compressed display face, hairline
// rules and a warm signal accent for match-critical information. Every value
// shown by these components comes from a real record.

struct ConsoleEyebrow: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.caption2.weight(.semibold))
            .tracking(1.1)
            .foregroundStyle(DS.Color.muted)
            .accessibilityLabel(text)
    }
}

struct ConsoleRule: View {
    var body: some View {
        Rectangle()
            .fill(DS.Color.hairline)
            .frame(height: 0.5)
            .accessibilityHidden(true)
    }
}

struct ConsolePageHeader<Trailing: View>: View {
    let eyebrow: String
    let title: String
    var detail: String?
    let trailing: Trailing

    init(eyebrow: String, title: String, detail: String? = nil,
         @ViewBuilder trailing: () -> Trailing) {
        self.eyebrow = eyebrow
        self.title = title
        self.detail = detail
        self.trailing = trailing()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                ConsoleEyebrow(text: eyebrow)
                Spacer(minLength: DS.Spacing.sm)
                trailing
            }
            Text(title)
                .font(.system(.largeTitle, design: .default).weight(.bold))
                .fontWidth(.compressed)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            if let detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(DS.Color.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension ConsolePageHeader where Trailing == EmptyView {
    init(eyebrow: String, title: String, detail: String? = nil) {
        self.init(eyebrow: eyebrow, title: title, detail: detail) { EmptyView() }
    }
}

struct ConsoleMetric: View {
    let label: String
    let value: String
    var detail: String?
    var tone: Color = DS.Color.ink

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            ConsoleEyebrow(text: label)
            Text(value)
                .font(.title2.weight(.semibold).monospacedDigit())
                .foregroundStyle(tone)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if let detail {
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct ConsoleStatus: View {
    let title: String
    var tone: Color = DS.Color.muted

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tone)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, DS.Spacing.sm + 2)
            .padding(.vertical, 4)
            .overlay {
                Capsule()
                    .strokeBorder(tone.opacity(0.45), lineWidth: 1)
            }
    }
}

/// Large compressed match identity and start time. The time is only rendered
/// when the schedule actually supplied one; no placeholder clock is invented.
struct MatchClock: View {
    let date: Date?
    var zone: TimeZone = .current
    var label: String?
    @AppStorage("clock24Hour") private var clock24Hour = false

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            if let label {
                ConsoleEyebrow(text: label)
            }
            if let date {
                Text(date, format: .dateTime.hour().minute())
                    .font(.system(.largeTitle, design: .default).weight(.bold))
                    .fontWidth(.compressed)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                    .environment(\.timeZone, zone)
                    .environment(\.locale, Locale(identifier: clock24Hour ? "en_GB" : "en_US"))
                Text(zone.abbreviation(for: date) ?? zone.identifier)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(DS.Color.muted)
            } else {
                Text("Time pending")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(DS.Color.muted)
            }
        }
    }
}

struct OperationsBar: View {
    let value: Double
    var tone: Color = DS.Color.mint

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rectangle().fill(DS.Color.hairline)
                Rectangle().fill(tone).frame(width: max(2, proxy.size.width * min(1, max(0, value))))
            }
        }
        .frame(height: 5)
        .clipShape(.rect(cornerRadius: 3))
        .accessibilityHidden(true)
    }
}
