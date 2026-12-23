import SwiftUI
import SwiftData

/// Home leads with one unmistakable focal point: the next match and its single
/// primary action. Quick actions sit next, then today's work, operations and a
/// collapsed "More for today" section keeps secondary tools out of the way.
struct TodayTabView: View {
    let openTab: (MainTabView.Tab) -> Void

    @Environment(CompetitionWorkspace.self) private var competition
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.teamWorkspace) private var shared
    @Query private var inventory: [InventoryItem]
    @Query private var tasks: [TaskItem]
    @Query(sort: \TeamEventRecord.date) private var localEvents: [TeamEventRecord]
    @Query(sort: \RobotIssue.updatedAt, order: .reverse) private var issues: [RobotIssue]
    @Query private var budgetCategories: [BudgetCategory]
    @Query private var financeEntries: [FinanceEntry]
    @Query private var purchaseRequests: [PurchaseRequest]
    @Query private var partPlans: [PartPlanLine]
    @Query private var teamMeetings: [TeamMeeting]
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var addingIssue = false
    @State private var addingTask = false
    @State private var showingMore = false

    private var critical: [RobotIssue] {
        issues.filter { $0.isOpen && $0.severity == IssueSeverity.critical.rawValue }
    }

    private var dueTasks: [TaskItem] {
        tasks.filter {
            $0.status != "done" && ($0.assignedToID == nil || $0.assignedToID == auth.currentUser?.id)
        }.sorted { ($0.deadline ?? .distantFuture) < ($1.deadline ?? .distantFuture) }
    }

    private var operationsSeason: Int { shared?.activeSeason ?? competition.season }
    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var financeSummary: FinanceSummary {
        OperationsMath.summary(categories: budgetCategories.filter { $0.season == operationsSeason },
                              entries: financeEntries.filter { $0.season == operationsSeason })
    }
    private var openPurchases: [PurchaseRequest] {
        purchaseRequests.filter { $0.isOpen && $0.season == operationsSeason }
    }
    private var pendingApprovals: [PurchaseRequest] {
        openPurchases.filter { $0.statusValue == .submitted }
    }
    private var nextMeeting: TeamMeeting? {
        teamMeetings.filter(\.isUpcoming).sorted { $0.date < $1.date }.first
    }
    private var partShortages: [PartPlanLine] {
        partPlans.filter { $0.shortage > 0 }
    }
    private var lowStock: [InventoryItem] {
        inventory.filter { $0.quantity <= $0.lowStockThreshold }
    }
    private var upcomingLocalEvents: [TeamEventRecord] {
        localEvents.filter { $0.date >= Calendar.current.startOfDay(for: .now) }
    }

    private var upcomingEvents: [FTCEvent] {
        (competition.events?.value ?? []).filter {
            ($0.lastDay ?? $0.firstDay ?? "") >= Date.now.formatted(.iso8601.year().month().day())
        }.sorted { ($0.firstDay ?? "9999") < ($1.firstDay ?? "9999") }
    }

    private var announcement: WorkspaceMessage? {
        guard let shared else { return nil }
        return shared.announcements.first(where: { $0.eventID != nil && $0.eventID == competition.selected?.id })
            ?? shared.announcements.first(where: { $0.eventID == nil })
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Color.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                        homeHeader
                        nextMatch
                        if shared?.team.canEdit != false {
                            quickActions
                        }
                        if let shared, let announcement {
                            announcementCard(announcement, workspace: shared)
                        }
                        todaySection
                        operationsSnapshot
                        moreSection
                    }
                    .padding(.horizontal, DS.Spacing.xl)
                    .padding(.top, DS.Spacing.sm)
                    .padding(.bottom, DS.Spacing.xxxl)
                    .frame(maxWidth: 640, alignment: .leading)
                    .frame(maxWidth: .infinity)
                }
                .refreshable { await competition.refreshAll() }
                .floatingTabBarClearance()
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        AccountSettingsView()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $addingIssue) { RobotIssueFormSheet() }
            .sheet(isPresented: $addingTask) { NavigationStack { TaskEditor() } }
        }
    }

    // MARK: Header

    private var homeHeader: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            if let team = auth.team {
                Button { openTab(.hub) } label: {
                    HStack(spacing: DS.Spacing.md) {
                        TeamIdentity(name: team.name, number: team.number)
                        Spacer(minLength: DS.Spacing.sm)
                        Image(systemName: "arrow.up.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(DS.Color.muted)
                            .accessibilityHidden(true)
                    }
                    .frame(maxWidth: .infinity, minHeight: DS.Control.minimum, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(HubPressStyle())
                .accessibilityHint("Open Team Hub")
            }
            if let shared, !shared.online || !shared.pending.isEmpty {
                NavigationLink {
                    SyncStatusView(workspace: shared)
                } label: {
                    Label(shared.online ? "\(shared.pending.count) waiting to sync" : "Working offline",
                          systemImage: shared.online ? "arrow.clockwise" : "wifi.slash")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DS.Color.muted)
                        .frame(minHeight: 32)
                }
            }
        }
    }

    // MARK: Focal point

    private var nextMatch: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            ConsoleEyebrow(text: "Next match")
            if let event = competition.selected, let match = competition.upcomingMatch, let detail = competition.detail {
                HStack(alignment: .top, spacing: DS.Spacing.lg) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(match.label)
                            .font(.system(.largeTitle, design: .default).weight(.bold))
                            .fontWidth(.compressed)
                            .monospacedDigit()
                            .foregroundStyle(DS.Color.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)
                            .accessibilityAddTraits(.isHeader)
                        Text(event.name)
                            .font(.subheadline)
                            .foregroundStyle(DS.Color.muted)
                            .lineLimit(2)
                    }
                    Spacer(minLength: 0)
                    MatchClock(date: match.scheduledDate, zone: event.zone)
                }
                if let entry = match.competitors.first(where: { $0.teamNumber == competition.teamNumber }) {
                    Label([entry.alliance.capitalized + " alliance", entry.station].compactMap { $0 }.joined(separator: " · "),
                          systemImage: "location")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                }
                if detail.hasCachedData || competition.connection == .offline {
                    Label("Cached schedule", systemImage: "clock.arrow.circlepath")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                }
                NavigationLink {
                    MatchDayBrief(event: event, match: match, directory: detail.directory)
                } label: {
                    Label("Open Match", systemImage: "arrow.right")
                }
                .buttonStyle(HubPrimaryAction())
            } else if let error = competition.eventError, !competition.loadingEvents {
                DataNotice(title: "Schedule unavailable", detail: error, icon: "wifi.exclamationmark") {
                    Task { await competition.refreshAll() }
                }
                Button { openTab(.competition) } label: {
                    Label("Open Event Schedule", systemImage: "calendar")
                }
                .buttonStyle(HubPrimaryAction())
            } else if competition.loadingEvents || competition.loadingDetail {
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    Text("Next match time")
                        .font(.system(.largeTitle, design: .default).weight(.bold))
                        .fontWidth(.compressed)
                        .monospacedDigit()
                        .foregroundStyle(DS.Color.ink)
                    Text("Loading schedule")
                        .font(.subheadline)
                        .foregroundStyle(DS.Color.muted)
                }
                .redacted(reason: .placeholder)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Loading schedule")
            } else {
                Text("No upcoming match")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(DS.Color.ink)
                if let event = competition.selected {
                    Text(event.name).foregroundStyle(DS.Color.muted)
                }
                Button { openTab(.competition) } label: {
                    Label("Open Event Schedule", systemImage: "calendar")
                }
                .buttonStyle(HubPrimaryAction())
            }
        }
        .modifier(HubSurface())
    }

    // MARK: Quick actions

    private var quickActions: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: DS.Spacing.sm),
                            count: textSize.isAccessibilitySize ? 1 : 3)
        return VStack(alignment: .leading, spacing: DS.Spacing.md) {
            ConsoleEyebrow(text: "Quick actions")
            LazyVGrid(columns: columns, spacing: DS.Spacing.sm) {
                quickAction("Scout a Match", icon: "binoculars") { openTab(.scout) }
                quickAction("Report a Robot Issue", icon: "wrench.and.screwdriver") { addingIssue = true }
                quickAction("Add a Task", icon: "plus") { addingTask = true }
            }
        }
    }

    private func quickAction(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DS.Color.ink)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(DS.Color.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(DS.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 86, alignment: .leading)
            .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(HubPressStyle())
        .accessibilityLabel(title)
    }

    // MARK: Announcement

    private func announcementCard(_ announcement: WorkspaceMessage, workspace: SharedWorkspace) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            ConsoleEyebrow(text: "Team announcement")
            AnnouncementRow(announcement: announcement, workspace: workspace)
        }
        .modifier(HubSurface())
    }

    // MARK: Today

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            ConsoleEyebrow(text: "Today")
            VStack(alignment: .leading, spacing: 0) {
                if critical.isEmpty && dueTasks.isEmpty {
                    Text("Nothing urgent. Critical robot issues and tasks assigned to you will show here.")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, DS.Spacing.md)
                }
                ForEach(Array(critical.prefix(3).enumerated()), id: \.element.id) { index, issue in
                    todayLink(issue.title, detail: "Critical robot issue", icon: "exclamationmark.octagon",
                              tone: DS.Color.allianceRed) { RobotIssueEditor(issue: issue) }
                    if index < min(critical.count, 3) - 1 || !dueTasks.isEmpty { HubHairline() }
                }
                ForEach(Array(dueTasks.prefix(4).enumerated()), id: \.element.id) { index, task in
                    NavigationLink {
                        TaskEditor(task: task)
                    } label: {
                        HStack(spacing: DS.Spacing.md) {
                            Image(systemName: "circle")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(DS.Color.muted)
                                .frame(width: 24)
                                .accessibilityHidden(true)
                            TaskRow(task: task)
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(DS.Color.muted)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, DS.Spacing.sm)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if index < min(dueTasks.count, 4) - 1 { HubHairline() }
                }
                if dueTasks.count > 4 {
                    HubHairline()
                    Text("\(dueTasks.count - 4) more open task\(dueTasks.count - 4 == 1 ? "" : "s")")
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                        .padding(.vertical, DS.Spacing.sm)
                }
                HubHairline()
                Button { openTab(.work) } label: {
                    HStack(spacing: DS.Spacing.sm) {
                        Text("See Team Tasks").font(.footnote.weight(.semibold)).foregroundStyle(DS.Color.accent)
                        Image(systemName: "arrow.right").font(.caption.weight(.bold)).foregroundStyle(DS.Color.accent).accessibilityHidden(true)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, DS.Spacing.xl)
            .background(DS.Color.surface, in: RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.row, style: .continuous)
                    .strokeBorder(DS.Color.hairline, lineWidth: 1)
            }
        }
    }

    private func todayLink<Destination: View>(_ title: String, detail: String, icon: String, tone: Color,
                                              @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: DS.Spacing.md) {
                Image(systemName: icon)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(tone)
                    .frame(width: 24)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(DS.Color.ink).lineLimit(2)
                    Text(detail).font(.caption).foregroundStyle(DS.Color.muted).lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(DS.Color.muted)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, DS.Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Operations

    private var operationsSnapshot: some View {
        NavigationLink {
            OperationsHubView()
        } label: {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                HStack {
                    ConsoleEyebrow(text: "Operations · Season \(operationsSeason)")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DS.Color.muted)
                        .accessibilityHidden(true)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: DS.Spacing.lg) { operationsMetrics }
                    VStack(alignment: .leading, spacing: DS.Spacing.sm) { operationsMetrics }
                }
                if !partShortages.isEmpty {
                    Text("\(partShortages.count) part\(partShortages.count == 1 ? "" : "s") short for the current build")
                        .font(.caption)
                        .foregroundStyle(DS.Color.signal)
                }
                HubHairline()
                HStack {
                    Text("Open Operations")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DS.Color.accent)
                    Spacer(minLength: 0)
                }
            }
            .modifier(HubSurface())
            .contentShape(Rectangle())
        }
        .buttonStyle(HubPressStyle())
        .accessibilityHint("Open team operations")
    }

    @ViewBuilder private var operationsMetrics: some View {
        if canCoordinate {
            ConsoleMetric(label: "Remaining plan",
                          value: financeSummary.plannedCents == 0 ? "—" : OperationsMath.compactMoney(financeSummary.remainingCents),
                          detail: financeSummary.plannedCents == 0 ? "No budget yet" : "\(OperationsMath.compactMoney(financeSummary.spentCents)) paid",
                          tone: financeSummary.overBudget ? DS.Color.allianceRed : DS.Color.ink)
            ConsoleMetric(label: "Approvals",
                          value: "\(pendingApprovals.count)",
                          detail: pendingApprovals.isEmpty ? "Nothing waiting" : OperationsMath.compactMoney(pendingApprovals.reduce(0) { $0 + max(0, $1.estimatedCents) }),
                          tone: pendingApprovals.isEmpty ? DS.Color.ink : DS.Color.signal)
        } else {
            ConsoleMetric(label: "Part shortages",
                          value: "\(partShortages.count)",
                          detail: partShortages.isEmpty ? "Build list is complete" : "Needs attention")
        }
        ConsoleMetric(label: "Next meeting",
                      value: nextMeeting.map { $0.date.formatted(.dateTime.month(.abbreviated).day()) } ?? "—",
                      detail: nextMeeting?.title ?? "None scheduled")
    }

    // MARK: Progressively disclosed secondary content

    private var moreSection: some View {
        DisclosureGroup(isExpanded: $showingMore) {
            VStack(alignment: .leading, spacing: DS.Spacing.xl) {
                if !upcomingEvents.isEmpty {
                    moreGroup("Upcoming competitions") {
                        ForEach(Array(upcomingEvents.prefix(4).enumerated()), id: \.element.id) { _, event in
                            Button {
                                competition.choose(event)
                                openTab(.competition)
                            } label: {
                                moreLink(event.name, detail: event.dateLabel ?? "Dates pending", icon: "flag.checkered")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                moreGroup("Calendar") {
                    NavigationLink {
                        TeamCalendarView()
                    } label: {
                        moreLink("Full Team Calendar", detail: nil, icon: "calendar")
                    }
                    .buttonStyle(.plain)
                    ForEach(Array(upcomingLocalEvents.prefix(4).enumerated()), id: \.element.id) { _, event in
                        NavigationLink {
                            localEventDetail(event)
                        } label: {
                            moreLink(event.name, detail: event.date.formatted(date: .abbreviated, time: .omitted), icon: "calendar.badge.clock")
                        }
                        .buttonStyle(.plain)
                    }
                }
                if !lowStock.isEmpty {
                    moreGroup("Inventory alerts") {
                        ForEach(Array(lowStock.prefix(4).enumerated()), id: \.element.id) { _, item in
                            NavigationLink {
                                InventoryEditor(item: item)
                            } label: {
                                moreLink(item.name, detail: "\(item.quantity) left", icon: "shippingbox")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                moreGroup("Tools") {
                    NavigationLink {
                        WorkspaceSearchView()
                    } label: {
                        moreLink("Search Workspace", detail: nil, icon: "magnifyingglass")
                    }
                    .buttonStyle(.plain)
                    NavigationLink {
                        InventoryInsightsView()
                    } label: {
                        moreLink("Inventory Insights", detail: nil, icon: "chart.bar")
                    }
                    .buttonStyle(.plain)
                    NavigationLink {
                        ChecklistHub(match: competition.upcomingMatch, event: competition.selected)
                    } label: {
                        moreLink("Run a Readiness Check", detail: nil, icon: "checklist")
                    }
                    .buttonStyle(.plain)
                    NavigationLink {
                        RobotSystemsView()
                    } label: {
                        moreLink("Robot & CAD", detail: nil, icon: "cpu")
                    }
                    .buttonStyle(.plain)
                    NavigationLink {
                        EngineeringSprintView()
                    } label: {
                        moreLink("Engineering Sprint", detail: nil, icon: "rectangle.3.group")
                    }
                    .buttonStyle(.plain)
                }
                moreGroup("Team readiness") {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: DS.Spacing.lg) { readinessMetrics }
                        VStack(alignment: .leading, spacing: DS.Spacing.sm) { readinessMetrics }
                    }
                }
            }
            .padding(.top, DS.Spacing.md)
        } label: {
            HStack {
                ConsoleEyebrow(text: "More for today")
                Spacer(minLength: 0)
                Text(showingMore ? "Hide" : "Show")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(DS.Color.muted)
            }
        }
        .tint(DS.Color.muted)
        .modifier(HubSurface())
    }

    private func moreGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DS.Color.ink)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func moreLink(_ title: String, detail: String?, icon: String) -> some View {
        HStack(spacing: DS.Spacing.sm) {
            Image(systemName: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(DS.Color.muted)
                .frame(width: 22)
                .accessibilityHidden(true)
            Text(title)
                .font(.footnote.weight(.medium))
                .foregroundStyle(DS.Color.ink)
                .lineLimit(2)
            if let detail {
                Text(detail).font(.caption).foregroundStyle(DS.Color.muted).lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(DS.Color.muted)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func localEventDetail(_ event: TeamEventRecord) -> some View {
        List {
            LabeledContent("Date", value: event.date.formatted(date: .abbreviated, time: .omitted))
            if !event.location.trimmed.isEmpty { LabeledContent("Location", value: event.location) }
            if !event.notes.trimmed.isEmpty { Text(event.notes) }
            ForEach(event.readinessChecklist.indices, id: \.self) { Text(event.readinessChecklist[$0]) }
        }
        .navigationTitle(event.name)
    }

    @ViewBuilder private var readinessMetrics: some View {
        metric("Critical issues", value: critical.count, icon: "exclamationmark.triangle")
        metric("Low stock", value: lowStock.count, icon: "shippingbox")
        metric("Open tasks", value: tasks.filter { $0.status != "done" }.count, icon: "checklist")
    }

    private func metric(_ label: String, value: Int, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Image(systemName: icon).font(.caption).foregroundStyle(.secondary)
            Text(value.formatted()).font(.title2.weight(.semibold).monospacedDigit())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
    }
}

struct TaskRow: View {
    let task: TaskItem

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            Text(task.title).font(.headline)
            if !task.tags.isEmpty {
                Text(task.tags.joined(separator: " · ")).font(.footnote).foregroundStyle(.secondary)
            }
            HStack {
                Text("\(task.priority.capitalized) priority")
                if let deadline = task.deadline {
                    Text(deadline, format: .dateTime.month(.abbreviated).day())
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, DS.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
