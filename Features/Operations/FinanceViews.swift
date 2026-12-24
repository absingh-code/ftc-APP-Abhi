import SwiftUI
import SwiftData

// MARK: - Overview

struct FinanceOverviewView: View {
    @Environment(\.teamWorkspace) private var shared
    @Query(sort: \BudgetCategory.name) private var categories: [BudgetCategory]
    @Query(sort: \FinanceEntry.date, order: .reverse) private var entries: [FinanceEntry]
    @State private var editingEntry: FinanceEntry?
    @State private var editingCategory: BudgetCategory?
    @State private var addingCategory = false
    @State private var newEntry = false
    @State private var newKind = FinanceKind.expense
    @State private var pickingCatalog = false
    @State private var pendingCatalogPart: CatalogPart?
    @State private var catalogEntryPart: CatalogPart?

    private var season: Int { shared?.activeSeason ?? 2026 }
    private var seasonCategories: [BudgetCategory] { categories.filter { $0.season == season } }
    private var seasonEntries: [FinanceEntry] { entries.filter { $0.season == season } }
    private var summary: FinanceSummary {
        OperationsMath.summary(categories: seasonCategories, entries: seasonEntries)
    }
    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var submitted: [FinanceEntry] { seasonEntries.filter { $0.statusValue == .submitted } }
    private var activeCategories: [BudgetCategory] {
        seasonCategories.sorted { $0.plannedCents > $1.plannedCents }
    }

    var body: some View {
        ScrollView {
            if canCoordinate {
                VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                    hero
                    metricGrid
                    if !submitted.isEmpty { pendingSection }
                    categorySection
                    ledgerSection
                    footer
                }
                .padding(.horizontal, DS.Spacing.xl)
                .padding(.top, DS.Spacing.lg)
                .padding(.bottom, DS.Spacing.xxl)
            } else {
                ContentUnavailableView("Finance is restricted",
                                       systemImage: "lock.shield",
                                       description: Text("Only coordinators (administrators, coaches and mentors) can read the budget, ledger and purchase records. Ask a coordinator if you need a report."))
                    .padding(.top, DS.Spacing.xxl)
            }
        }
        .background(DS.Color.canvas)
        .navigationTitle("Finance")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if canCoordinate {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    addMenu
                    ShareLink(item: csv) {
                        Label("Export ledger", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .sheet(item: $editingEntry) { entry in
            NavigationStack { FinanceEntryEditor(entry: entry) }
        }
        .sheet(isPresented: $addingCategory) {
            NavigationStack { FinanceCategoryEditor() }
        }
        .sheet(item: $editingCategory) { category in
            NavigationStack { FinanceCategoryEditor(category: category) }
        }
        .sheet(isPresented: $newEntry) {
            NavigationStack { FinanceEntryEditor(initialKind: newKind) }
        }
        .sheet(isPresented: $pickingCatalog, onDismiss: {
            if let part = pendingCatalogPart {
                pendingCatalogPart = nil
                catalogEntryPart = part
            }
        }) {
            PartsCatalogPicker { part in pendingCatalogPart = part }
        }
        .sheet(item: $catalogEntryPart) { part in
            NavigationStack { FinanceEntryEditor(initialKind: .expense, catalogPart: part) }
        }
    }

    private var addMenu: some View {
        Menu {
            Button("Add part from catalog", systemImage: "square.grid.2x2") {
                pickingCatalog = true
            }
            Button("Record expense", systemImage: "minus.circle") {
                newKind = .expense
                newEntry = true
            }
            Button("Record income", systemImage: "plus.circle") {
                newKind = .income
                newEntry = true
            }
            Button("Add budget category", systemImage: "folder.badge.plus") { addingCategory = true }
        } label: {
            Label("Add finance record", systemImage: "plus")
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            ConsoleEyebrow(text: summary.plannedCents == 0 ? "Season \(season) plan" : "Season \(season) remaining")
            Text(OperationsMath.money(summary.remainingCents))
                .font(.system(.largeTitle, design: .default).weight(.bold))
                .fontWidth(.compressed)
                .monospacedDigit()
                .foregroundStyle(summary.overBudget ? DS.Color.allianceRed : DS.Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .accessibilityLabel(summary.overBudget
                                    ? "Over budget by \(OperationsMath.money(abs(summary.remainingCents)))"
                                    : "\(OperationsMath.money(summary.remainingCents)) remaining")
            if summary.plannedCents == 0 {
                Text("Add categories to set the season plan. Nothing is pre-filled and no money moves in this app.")
                    .font(.subheadline)
                    .foregroundStyle(DS.Color.muted)
                Button("Set a budget", systemImage: "folder.badge.plus") { addingCategory = true }
                    .buttonStyle(.borderedProminent)
                    .tint(DS.Color.action)
                    .disabled(!canCoordinate)
            } else {
                OperationsBar(value: OperationsMath.progress(spent: summary.spentCents,
                                                             committed: summary.committedCents,
                                                             planned: summary.plannedCents),
                              tone: summary.overBudget ? DS.Color.allianceRed : DS.Color.mint)
                Text("\(OperationsMath.money(summary.spentCents)) paid · \(OperationsMath.money(summary.committedCents)) committed · \(OperationsMath.money(summary.plannedCents)) planned")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var metricGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading),
                            GridItem(.flexible(), alignment: .leading)],
                  spacing: DS.Spacing.lg) {
            ConsoleMetric(label: "Planned", value: OperationsMath.money(summary.plannedCents))
            ConsoleMetric(label: "Paid", value: OperationsMath.money(summary.spentCents))
            ConsoleMetric(label: "Committed", value: OperationsMath.money(summary.committedCents))
            ConsoleMetric(label: "Recorded income", value: OperationsMath.money(summary.incomeCents),
                          detail: "Only received income counts")
        }
    }

    private var pendingSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            ConsoleRule()
            ConsoleEyebrow(text: "Waiting on a coordinator")
            ForEach(submitted.prefix(4)) { entry in
                Button {
                    editingEntry = entry
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: DS.Spacing.md) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.purpose.trimmed.isEmpty ? (entry.vendor.trimmed.isEmpty ? "Expense" : entry.vendor) : entry.purpose)
                                .font(.body.weight(.medium))
                                .foregroundStyle(DS.Color.ink)
                            Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption).foregroundStyle(DS.Color.muted)
                        }
                        Spacer(minLength: DS.Spacing.sm)
                        Text(OperationsMath.money(entry.amountCents))
                            .font(.subheadline.monospacedDigit()).foregroundStyle(DS.Color.signal)
                    }
                    .frame(minHeight: DS.Control.minimum)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 0) {
            ConsoleRule()
            HStack {
                Text("Budget categories")
                    .font(.headline)
                    .foregroundStyle(DS.Color.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if canCoordinate {
                    Button("Add", systemImage: "plus") { addingCategory = true }
                        .font(.subheadline.weight(.semibold))
                }
            }
            .padding(.vertical, DS.Spacing.sm)
            if activeCategories.isEmpty {
                Text("No categories yet. The plan is not the same as cash on hand; record income separately when it is received.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .padding(.bottom, DS.Spacing.md)
            }
            ForEach(activeCategories) { category in
                categoryRow(category)
                ConsoleRule()
            }
        }
    }

    private func categoryRow(_ category: BudgetCategory) -> some View {
        let spent = OperationsMath.spentCents(category.id, entries: seasonEntries)
        let committed = OperationsMath.committedCents(category.id, entries: seasonEntries)
        let remaining = category.plannedCents - spent - committed
        return Button {
            editingCategory = category
        } label: {
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                HStack(alignment: .firstTextBaseline) {
                    Text(category.name).font(.body.weight(.medium)).foregroundStyle(DS.Color.ink)
                    Spacer(minLength: DS.Spacing.sm)
                    Text(OperationsMath.money(category.plannedCents))
                        .font(.subheadline.monospacedDigit()).foregroundStyle(DS.Color.ink)
                }
                OperationsBar(value: OperationsMath.progress(spent: spent, committed: committed, planned: category.plannedCents),
                              tone: remaining < 0 ? DS.Color.allianceRed : DS.Color.mint)
                Text("\(OperationsMath.money(spent)) paid · \(OperationsMath.money(committed)) committed · \(remaining < 0 ? OperationsMath.money(-remaining) + " over" : OperationsMath.money(remaining) + " left")")
                    .font(.caption)
                    .foregroundStyle(DS.Color.muted)
            }
            .padding(.vertical, DS.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!canCoordinate)
    }

    private var ledgerSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            ConsoleRule()
            HStack {
                Text("Ledger")
                    .font(.headline)
                    .foregroundStyle(DS.Color.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("\(seasonEntries.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(DS.Color.muted)
            }
            .padding(.vertical, DS.Spacing.sm)
            if seasonEntries.isEmpty {
                Text("No finance records. A submitted expense does not affect the plan until it is approved.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.muted)
                    .padding(.bottom, DS.Spacing.md)
            }
            ForEach(Array(seasonEntries.prefix(80))) { entry in
                Button {
                    editingEntry = entry
                } label: {
                    FinanceLedgerRow(entry: entry, category: categories.first { $0.id == entry.categoryID })
                }
                .buttonStyle(.plain)
                ConsoleRule()
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("Totals use integer cents. Approved expenses reserve their unpaid balance; only recorded payments count as spent. Canceled records stay in the ledger for history but leave every total. Finance records are limited to this workspace.")
                .font(.caption)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            NavigationLink {
                ProcurementView()
            } label: {
                Label("Open procurement", systemImage: "shippingbox")
            }
            .font(.subheadline.weight(.semibold))
        }
    }

    private var csv: String {
        var rows: [[String]] = [["date", "kind", "status", "category", "vendor", "purpose", "amount_cents", "paid_cents", "requested_by", "approved_by"]]
        for entry in seasonEntries {
            rows.append([
                ISO8601DateFormatter().string(from: entry.date),
                entry.kindValue.rawValue,
                entry.statusValue.rawValue,
                categories.first { $0.id == entry.categoryID }?.name ?? "",
                entry.vendor,
                entry.purpose,
                String(entry.amountCents),
                String(entry.paidCents),
                entry.requestedBy,
                entry.approvedBy ?? ""
            ])
        }
        return rows.map { $0.map(CSVExporter.escape).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }
}

private struct FinanceLedgerRow: View {
    let entry: FinanceEntry
    let category: BudgetCategory?

    private var tone: Color {
        switch entry.statusValue {
        case .paid, .received: DS.Color.ink
        case .approved: DS.Color.mint
        case .submitted: DS.Color.signal
        case .canceled: DS.Color.muted
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: DS.Spacing.md) {
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.purpose.trimmed.isEmpty ? (entry.vendor.trimmed.isEmpty ? entry.kindValue.label : entry.vendor) : entry.purpose)
                    .font(.body.weight(.medium))
                    .foregroundStyle(entry.statusValue == .canceled ? DS.Color.muted : DS.Color.ink)
                    .strikethrough(entry.statusValue == .canceled)
                HStack(spacing: DS.Spacing.xs) {
                    Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    if let category { Text("· \(category.name)") }
                    if !entry.vendor.trimmed.isEmpty, !entry.purpose.trimmed.isEmpty { Text("· \(entry.vendor)") }
                }
                .font(.caption)
                .foregroundStyle(DS.Color.muted)
                Text(entry.statusValue.label + (entry.kindValue == .expense && entry.outstandingCents > 0 && entry.statusValue == .approved
                                                ? " · \(OperationsMath.money(entry.outstandingCents)) open" : ""))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(tone)
            }
            Spacer(minLength: DS.Spacing.sm)
            Text(OperationsMath.ledgerAmount(entry))
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(tone)
        }
        .padding(.vertical, DS.Spacing.md)
        .frame(minHeight: DS.Control.minimum)
        .contentShape(Rectangle())
    }
}

// MARK: - Entry editor

struct FinanceEntryEditor: View {
    var entry: FinanceEntry?
    @Environment(\.modelContext) private var context
    @Environment(\.teamWorkspace) private var shared
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthenticationViewModel.self) private var auth
    @Query(sort: \BudgetCategory.name) private var categories: [BudgetCategory]

    @State private var kind: FinanceKind
    @State private var amount = ""
    @State private var paid = ""
    @State private var status: FinanceStatus
    @State private var date = Date.now
    @State private var categoryID: UUID?
    @State private var vendor = ""
    @State private var purpose = ""
    @State private var error: String?
    @State private var confirmingDelete = false
    @State private var pickingCatalog = false

    init(entry: FinanceEntry? = nil, initialKind: FinanceKind = .expense, catalogPart: CatalogPart? = nil) {
        self.entry = entry
        let resolved = entry?.kindValue ?? initialKind
        _kind = State(initialValue: resolved)
        _status = State(initialValue: entry?.statusValue ?? .submitted)
        _amount = State(initialValue: entry.map { OperationsMath.plainMoney($0.amountCents) }
            ?? catalogPart.map { OperationsMath.plainMoney($0.estimatedCents) } ?? "")
        _paid = State(initialValue: entry.map { OperationsMath.plainMoney($0.paidCents) } ?? "")
        _vendor = State(initialValue: catalogPart?.vendor ?? "")
        _purpose = State(initialValue: catalogPart.map { PartsCatalog.reference(for: $0) } ?? "")
    }

    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var targetSeason: Int { entry?.season ?? shared?.activeSeason ?? 2026 }
    private var seasonCategories: [BudgetCategory] {
        categories.filter { $0.season == targetSeason }
    }
    private var availableStatuses: [FinanceStatus] { FinanceStatus.options(for: kind) }
    private var parsedAmount: Int? { OperationsMath.cents(from: amount) }
    private var parsedPaid: Int? { paid.trimmed.isEmpty ? 0 : OperationsMath.cents(from: paid) }

    var body: some View {
        Form {
            Section("Record") {
                Picker("Type", selection: $kind) {
                    ForEach(FinanceKind.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                .onChange(of: kind) { _, value in
                    if !FinanceStatus.options(for: value).contains(status) {
                        status = .submitted
                    }
                }
                TextField("Amount (USD)", text: $amount)
                    .keyboardType(.decimalPad)
                    .textInputAutocapitalization(.never)
                if kind == .expense {
                    TextField("Already paid (optional)", text: $paid)
                        .keyboardType(.decimalPad)
                        .textInputAutocapitalization(.never)
                }
                Picker("Status", selection: $status) {
                    ForEach(availableStatuses) { Text($0.label).tag($0) }
                }
                if kind == .expense, status == .paid, (parsedPaid ?? 0) == 0 {
                    Text("Enter the amount paid before marking this expense paid.")
                        .font(.footnote).foregroundStyle(DS.Color.signal)
                }
                DatePicker("Date", selection: $date, displayedComponents: .date)
            }
            Section("Detail") {
                Picker("Budget category", selection: $categoryID) {
                    Text("Uncategorized").tag(nil as UUID?)
                    ForEach(seasonCategories) { category in
                        Text(category.name).tag(Optional(category.id))
                    }
                    if let categoryID, !seasonCategories.contains(where: { $0.id == categoryID }) {
                        Text("Previous category").tag(Optional(categoryID))
                    }
                }
                TextField("Vendor", text: $vendor)
                TextField("Purpose", text: $purpose, axis: .vertical).lineLimit(2...4)
                Button("Choose from parts catalog", systemImage: "square.grid.2x2") {
                    pickingCatalog = true
                }
                .disabled(!canCoordinate)
            }
            if !canCoordinate {
                Section {
                    Text("Only coordinators (administrators, coaches and mentors) can read or change finance records.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            FormSaveError(message: error)
            if entry != nil, canCoordinate {
                Section {
                    Button("Delete record", role: .destructive) { confirmingDelete = true }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(DS.Color.canvas)
        .navigationTitle(entry == nil ? "New Finance Record" : "Finance Record")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!canSave)
            }
        }
        .onAppear(perform: populate)
        .sheet(isPresented: $pickingCatalog) {
            PartsCatalogPicker { part in applyCatalog(part) }
        }
        .confirmationDialog("Delete this record?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The ledger entry is removed from this workspace. This does not refund or transfer money.")
        }
    }

    private func applyCatalog(_ part: CatalogPart) {
        vendor = part.vendor
        purpose = PartsCatalog.reference(for: part)
        amount = OperationsMath.plainMoney(part.estimatedCents)
        error = nil
    }

    private var canSave: Bool {
        guard canCoordinate, auth.currentUser != nil, let parsedAmount, parsedAmount > 0 else { return false }
        if kind == .income { return true }
        guard let parsedPaid, !(status == .paid && parsedPaid == 0) else { return false }
        return parsedPaid <= parsedAmount
    }

    private func populate() {
        guard let entry else {
            status = .submitted
            return
        }
        kind = entry.kindValue
        amount = OperationsMath.plainMoney(entry.amountCents)
        paid = entry.paidCents == 0 ? "" : OperationsMath.plainMoney(entry.paidCents)
        status = entry.statusValue
        date = entry.date
        categoryID = entry.categoryID
        vendor = entry.vendor
        purpose = entry.purpose
    }

    private func save() {
        guard canCoordinate else {
            error = "Only a coordinator (administrator, coach or mentor) can change finance records."
            return
        }
        guard let user = auth.currentUser else {
            error = "Sign in again before saving a finance record."
            return
        }
        guard let cents = parsedAmount, cents > 0 else {
            error = "Enter an amount greater than zero, with up to two decimal places."
            return
        }
        let paidCents = kind == .expense ? (parsedPaid ?? 0) : 0
        guard paidCents <= cents else {
            error = "The amount already paid cannot exceed the approved amount."
            return
        }
        let resolvedStatus = status
        if resolvedStatus == .paid, paidCents == 0 {
            error = "Enter the amount paid before marking this expense paid."
            return
        }
        let row = entry ?? FinanceEntry(amountCents: cents, requestedBy: user.id, season: shared?.activeSeason ?? 2026)
        if entry == nil { context.insert(row) }
        row.kind = kind.rawValue
        row.amountCents = cents
        row.paidCents = paidCents
        row.date = date
        row.categoryID = categoryID
        row.vendor = vendor.trimmed
        row.purpose = purpose.trimmed
        row.status = resolvedStatus.rawValue
        row.requestedBy = entry?.requestedBy ?? user.id
        row.season = entry?.season ?? shared?.activeSeason ?? 2026
        if [.approved, .paid, .received].contains(resolvedStatus) {
            let previouslyApproved = entry.map { [.approved, .paid, .received].contains($0.statusValue) } ?? false
            row.approvedBy = previouslyApproved ? (entry?.approvedBy ?? user.id) : user.id
        } else {
            row.approvedBy = nil
        }
        row.updatedAt = .now
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t save this record. Your entries are still here."
        }
    }

    private func delete() {
        guard let entry, canCoordinate else { return }
        context.delete(entry)
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t delete this record. Try again."
        }
    }

}

// MARK: - Budget category editor

struct FinanceCategoryEditor: View {
    var category: BudgetCategory?
    @Environment(\.modelContext) private var context
    @Environment(\.teamWorkspace) private var shared
    @Environment(\.dismiss) private var dismiss
    @Query private var entries: [FinanceEntry]
    @Query private var purchases: [PurchaseRequest]
    @State private var name = ""
    @State private var amount = ""
    @State private var season = 2026
    @State private var error: String?
    @State private var confirmingDelete = false

    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var linkedEntries: Int {
        guard let category else { return 0 }
        return entries.filter { $0.categoryID == category.id }.count
    }
    private var linkedPurchases: Int {
        guard let category else { return 0 }
        return purchases.filter { $0.categoryID == category.id }.count
    }
    private var linkedRecords: Int { linkedEntries + linkedPurchases }

    var body: some View {
        Form {
            Section("Category") {
                TextField("Name", text: $name)
                TextField("Planned amount (USD)", text: $amount)
                    .keyboardType(.decimalPad)
                Stepper("Season: \(String(season))", value: $season, in: 2019...2100)
            }
            Section {
                Text("The planned amount is a team decision, not a bank balance. Leave it at zero until the team approves a number.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            FormSaveError(message: error)
            if category != nil, canCoordinate {
                Section {
                    Button("Delete category", role: .destructive) { confirmingDelete = true }
                } footer: {
                    Text(linkedRecords == 0
                         ? "This category has no linked ledger or purchase records."
                         : "\(linkedRecords) linked records will become uncategorized. Their amounts and statuses are kept.")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(DS.Color.canvas)
        .navigationTitle(category == nil ? "New Category" : "Budget Category")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!canCoordinate || name.trimmed.isEmpty || shared?.team.canEdit == false)
            }
        }
        .onAppear {
            if let category {
                name = category.name
                amount = category.plannedCents == 0 ? "" : OperationsMath.plainMoney(category.plannedCents)
                season = category.season
            } else {
                season = shared?.activeSeason ?? 2026
            }
        }
        .confirmationDialog("Delete this category?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        }
    }

    private func save() {
        guard canCoordinate else {
            error = "Only a coordinator (administrator, coach or mentor) can change the budget plan."
            return
        }
        guard let cents = OperationsMath.cents(from: amount.isEmpty ? "0" : amount) else {
            error = "Enter a planned amount with up to two decimal places."
            return
        }
        let row = category ?? BudgetCategory(name: name.trimmed, season: season)
        if category == nil { context.insert(row) }
        row.name = name.trimmed
        row.plannedCents = cents
        row.season = season
        row.updatedAt = .now
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t save this category. Try again."
        }
    }

    private func delete() {
        guard let category, canCoordinate else { return }
        for entry in entries where entry.categoryID == category.id {
            entry.categoryID = nil
            entry.updatedAt = .now
        }
        for request in purchases where request.categoryID == category.id {
            request.categoryID = nil
            request.updatedAt = .now
        }
        context.delete(category)
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t delete this category. Try again."
        }
    }
}

