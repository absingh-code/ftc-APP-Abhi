import SwiftUI
import SwiftData

struct WorkspaceSearchView: View {
    @Environment(\.teamWorkspace) private var shared
    @Query(sort: \InventoryItem.name) private var parts: [InventoryItem]
    @Query(sort: \TaskItem.title) private var tasks: [TaskItem]
    @Query(sort: \TeamEventRecord.date) private var events: [TeamEventRecord]
    @Query(sort: \FinanceEntry.date, order: .reverse) private var finance: [FinanceEntry]
    @Query(sort: \PurchaseRequest.created, order: .reverse) private var purchases: [PurchaseRequest]
    @Query(sort: \TeamMeeting.date, order: .reverse) private var meetings: [TeamMeeting]
    @Query(sort: \PartPlanLine.partName) private var partPlans: [PartPlanLine]
    @State private var query = ""
    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private func matches(_ value: String) -> Bool {
        query.trimmed.isEmpty || value.localizedCaseInsensitiveContains(query.trimmed)
    }
    var body: some View {
        List {
            Section("Inventory") {
                ForEach(parts.filter { matches($0.name + " " + $0.location) }.prefix(50)) { item in
                    NavigationLink { InventoryEditor(item: item) } label: {
                        LabeledContent(item.name, value: "\(item.quantity) in stock")
                    }
                }
            }
            Section("Tasks") {
                ForEach(tasks.filter { matches($0.title + " " + $0.tags.joined(separator: " ")) }.prefix(50)) { task in
                    NavigationLink { TaskEditor(task: task) } label: { TaskRow(task: task) }
                }
            }
            Section("Team events") {
                ForEach(events.filter { matches($0.name + " " + $0.location) }.prefix(50)) { event in
                    VStack(alignment: .leading) {
                        Text(event.name)
                        Text(event.date.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                        if !event.location.isEmpty { Text(event.location).font(.caption) }
                    }
                }
            }
            if canCoordinate {
                Section("Finance") {
                    let rows = finance.filter { matches($0.vendor + " " + $0.purpose + " " + $0.kindValue.label) }
                    if rows.isEmpty {
                        Text("No matching ledger records.").foregroundStyle(.secondary)
                    }
                    ForEach(rows.prefix(50)) { entry in
                        NavigationLink {
                            FinanceEntryEditor(entry: entry)
                        } label: {
                            LabeledContent(entry.purpose.trimmed.isEmpty ? entry.kindValue.label : entry.purpose,
                                           value: OperationsMath.money(entry.amountCents))
                        }
                    }
                }
                Section("Procurement") {
                    let rows = purchases.filter { matches($0.title + " " + $0.vendor + " " + $0.notes) }
                    if rows.isEmpty {
                        Text("No matching purchase requests.").foregroundStyle(.secondary)
                    }
                    ForEach(rows.prefix(50)) { request in
                        NavigationLink {
                            PurchaseEditor(request: request)
                        } label: {
                            LabeledContent(request.title, value: request.statusValue.label)
                        }
                    }
                }
            }
            Section("Part plan") {
                let rows = partPlans.filter { matches($0.partName + " " + $0.partNumber + " " + $0.robotRevision + " " + $0.notes) }
                if rows.isEmpty {
                    Text("No matching part plan lines.").foregroundStyle(.secondary)
                }
                ForEach(rows.prefix(50)) { line in
                    NavigationLink {
                        PartPlanEditor(line: line)
                    } label: {
                        LabeledContent(line.partName, value: line.shortage == 0 ? "Ready" : "\(line.shortage) short")
                    }
                }
            }
            Section("Meetings") {
                let rows = meetings.filter { matches($0.title + " " + $0.agenda + " " + $0.decisions + " " + $0.facilitator) }
                if rows.isEmpty {
                    Text("No matching meetings.").foregroundStyle(.secondary)
                }
                ForEach(rows.prefix(50)) { meeting in
                    NavigationLink {
                        MeetingEditor(meeting: meeting)
                    } label: {
                        LabeledContent(meeting.title,
                                       value: meeting.date.formatted(date: .abbreviated, time: .omitted))
                    }
                }
            }
        }.navigationTitle("Workspace Search").searchable(text: $query, prompt: "Parts, tasks, events, meetings")
    }
}

struct InventoryInsightsView: View {
    @Query(sort: \InventoryItem.name) private var parts: [InventoryItem]
    private var low: [InventoryItem] { parts.filter { $0.quantity <= $0.lowStockThreshold } }
    var body: some View {
        List {
            Section("Stock overview") {
                LabeledContent("Tracked part types", value: String(parts.count))
                LabeledContent("Out of stock", value: String(parts.filter { $0.quantity == 0 }.count))
                LabeledContent("At or below threshold", value: String(low.count))
                LabeledContent("Under maintenance", value: String(parts.filter { $0.status == "maintenance" }.count))
            }
            Section("Restock list") {
                if low.isEmpty { Text("No parts at or below their threshold.").foregroundStyle(.secondary) }
                ForEach(low) { item in
                    NavigationLink { InventoryEditor(item: item) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name)
                            Text("\(item.quantity) available · threshold \(item.lowStockThreshold)").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }.navigationTitle("Inventory Insights")
    }
}
