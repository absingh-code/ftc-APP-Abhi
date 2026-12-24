import SwiftUI
import SwiftData

/// Operations is the team's back office: the season plan, what has actually
/// been spent, what is committed, what still needs approval, the part plan for
/// the current robot revision and the meeting record. It is deliberately one
/// level below Hub so match-day screens stay focused.
struct OperationsHubView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.teamWorkspace) private var shared
    @Query private var categories: [BudgetCategory]
    @Query private var entries: [FinanceEntry]
    @Query private var purchases: [PurchaseRequest]
    @Query private var plans: [PartPlanLine]
    @Query private var meetings: [TeamMeeting]

    private var season: Int { shared?.activeSeason ?? 2026 }
    private var seasonCategories: [BudgetCategory] { categories.filter { $0.season == season } }
    private var seasonEntries: [FinanceEntry] { entries.filter { $0.season == season } }
    private var summary: FinanceSummary {
        OperationsMath.summary(categories: seasonCategories, entries: seasonEntries)
    }
    private var submitted: [PurchaseRequest] {
        purchases.filter { $0.statusValue == .submitted && $0.season == season }
    }
    private var openRequests: [PurchaseRequest] {
        purchases.filter { $0.isOpen && $0.season == season }
    }
    private var shortages: [PartPlanLine] {
        plans.filter { $0.shortage > 0 }
    }
    private var nextMeeting: TeamMeeting? {
        meetings.filter(\.isUpcoming).sorted { $0.date < $1.date }.first
    }
    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                ConsolePageHeader(eyebrow: "Team \(auth.team?.number ?? 0) · Season \(season)",
                                  title: "Operations",
                                  detail: "Plan the season, approve spending and keep the meeting record.") {
                    ConsoleStatus(title: shared?.team.roleLabel ?? "Read only",
                                  tone: canCoordinate ? DS.Color.mint : DS.Color.muted)
                }

                if canCoordinate {
                    financePanel
                    metrics
                    approvals
                } else {
                    restrictedFinance
                    sharedMetrics
                }
                directory
                disclaimer
            }
            .padding(.horizontal, DS.Spacing.xl)
            .padding(.top, DS.Spacing.lg)
            .padding(.bottom, DS.Spacing.xxl)
        }
        .background(DS.Color.canvas)
        .navigationTitle("Operations")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var financePanel: some View {
        NavigationLink {
            FinanceOverviewView()
        } label: {
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                HStack {
                    ConsoleEyebrow(text: summary.plannedCents == 0 ? "No budget plan yet" : "Remaining plan")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DS.Color.muted)
                        .accessibilityHidden(true)
                }
                Text(OperationsMath.money(summary.remainingCents))
                    .font(.system(.largeTitle, design: .default).weight(.bold))
                    .fontWidth(.compressed)
                    .monospacedDigit()
                    .foregroundStyle(summary.overBudget ? DS.Color.allianceRed : DS.Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if summary.plannedCents == 0 {
                    Text("Set a season plan to track spending and commitments.")
                        .font(.subheadline)
                        .foregroundStyle(DS.Color.muted)
                } else {
                    Text("\(OperationsMath.money(summary.spentCents)) paid · \(OperationsMath.money(summary.committedCents)) committed · \(OperationsMath.money(summary.plannedCents)) planned")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                OperationsBar(value: OperationsMath.progress(spent: summary.spentCents,
                                                             committed: summary.committedCents,
                                                             planned: summary.plannedCents),
                              tone: summary.overBudget ? DS.Color.allianceRed : DS.Color.mint)
            }
            .padding(DS.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DS.Color.surface)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(summary.overBudget ? DS.Color.allianceRed : DS.Color.signal)
                    .frame(width: 3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Open finance")
    }

    private var restrictedFinance: some View {
        HStack(alignment: .top, spacing: DS.Spacing.sm) {
            Image(systemName: "lock.shield")
                .foregroundStyle(DS.Color.muted)
                .accessibilityHidden(true)
            Text("Finance, budget and purchase records are limited to coordinators (administrators, coaches and mentors). The part plan and meeting minutes remain available to the team.")
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, DS.Spacing.sm)
    }

    private var sharedMetrics: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: DS.Spacing.lg) { sharedMetricItems }
            VStack(alignment: .leading, spacing: DS.Spacing.lg) { sharedMetricItems }
        }
    }

    @ViewBuilder private var sharedMetricItems: some View {
        ConsoleMetric(label: "Part shortages",
                      value: "\(shortages.count)",
                      detail: OperationsMath.money(OperationsMath.totalShortageCents(shortages)))
        ConsoleMetric(label: "Next meeting",
                      value: nextMeeting.map { $0.date.formatted(.dateTime.month(.abbreviated).day()) } ?? "—",
                      detail: nextMeeting?.title ?? "None scheduled")
    }

    private var metrics: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: DS.Spacing.lg) { metricItems }
            VStack(alignment: .leading, spacing: DS.Spacing.lg) { metricItems }
        }
    }

    @ViewBuilder private var metricItems: some View {
        ConsoleMetric(label: "Awaiting approval",
                      value: "\(submitted.count)",
                      detail: OperationsMath.money(submitted.reduce(0) { $0 + max(0, $1.estimatedCents) }),
                      tone: submitted.isEmpty ? DS.Color.ink : DS.Color.signal)
        ConsoleMetric(label: "Open procurement",
                      value: "\(openRequests.count)",
                      detail: OperationsMath.money(OperationsMath.openPurchaseCents(openRequests)))
        ConsoleMetric(label: "Part shortages",
                      value: "\(shortages.count)",
                      detail: OperationsMath.money(OperationsMath.totalShortageCents(shortages)))
    }

    @ViewBuilder private var approvals: some View {
        if !submitted.isEmpty {
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleRule()
                ConsoleEyebrow(text: "Needs a decision")
                ForEach(submitted.prefix(3)) { request in
                    NavigationLink {
                        PurchaseEditor(request: request)
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: DS.Spacing.md) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(request.title).font(.body.weight(.medium)).foregroundStyle(DS.Color.ink)
                                Text(request.vendor.trimmed.isEmpty ? "Vendor not recorded" : request.vendor)
                                    .font(.caption).foregroundStyle(DS.Color.muted)
                            }
                            Spacer(minLength: DS.Spacing.sm)
                            Text(OperationsMath.money(request.estimatedCents))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(DS.Color.ink)
                        }
                        .frame(minHeight: DS.Control.minimum)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                NavigationLink {
                    ProcurementView()
                } label: {
                    Text("Open procurement").font(.subheadline.weight(.semibold))
                }
            }
        }
    }

    private var directory: some View {
        VStack(alignment: .leading, spacing: 0) {
            if canCoordinate {
                ConsoleRule()
                NavigationLink {
                    FinanceOverviewView()
                } label: {
                    OperationsDirectoryRow(title: "Finance & budget",
                                           detail: "\(seasonEntries.count) ledger records · season \(season)",
                                           value: OperationsMath.compactMoney(summary.remainingCents),
                                           icon: "banknote")
                }
                .buttonStyle(.plain)
                ConsoleRule()
                NavigationLink {
                    ProcurementView()
                } label: {
                    OperationsDirectoryRow(title: "Procurement",
                                           detail: "Requests from draft to received",
                                           value: "\(openRequests.count) open",
                                           icon: "shippingbox")
                }
                .buttonStyle(.plain)
                ConsoleRule()
            }
            NavigationLink {
                PartPlanView()
            } label: {
                OperationsDirectoryRow(title: "Part plan",
                                       detail: "Required parts against stock on hand",
                                       value: "\(shortages.count) short",
                                       icon: "square.stack.3d.up")
            }
            .buttonStyle(.plain)
            ConsoleRule()
            NavigationLink {
                MeetingsView()
            } label: {
                OperationsDirectoryRow(title: "Meetings",
                                       detail: nextMeeting.map { $0.date.formatted(date: .abbreviated, time: .shortened) } ?? "No meeting scheduled",
                                       value: "\(meetings.count)",
                                       icon: "person.3")
            }
            .buttonStyle(.plain)
            ConsoleRule()
        }
    }

    private var disclaimer: some View {
        Text(canCoordinate
             ? "Finance, budget and purchase records are readable and editable only by coordinators (administrators, coaches and mentors). Every total is calculated from the records shown, in USD; nothing here moves money or places an order."
             : "You can read the part plan and meeting minutes. Finance, budget and purchase records are limited to coordinators (administrators, coaches and mentors).")
            .font(.caption)
            .foregroundStyle(DS.Color.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct OperationsDirectoryRow: View {
    let title: String
    let detail: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(DS.Color.ink)
                .frame(width: 26, alignment: .leading)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.medium)).foregroundStyle(DS.Color.ink)
                Text(detail).font(.caption).foregroundStyle(DS.Color.muted)
            }
            Spacer(minLength: DS.Spacing.sm)
            Text(value).font(.subheadline.monospacedDigit()).foregroundStyle(DS.Color.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(DS.Color.muted.opacity(0.7))
                .accessibilityHidden(true)
        }
        .frame(minHeight: DS.Control.editorial)
        .contentShape(Rectangle())
    }
}
