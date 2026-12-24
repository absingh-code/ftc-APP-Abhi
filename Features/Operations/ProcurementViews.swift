import SwiftUI
import SwiftData

// MARK: - Procurement

struct ProcurementView: View {
    @Environment(\.teamWorkspace) private var shared
    @Query(sort: \PurchaseRequest.created, order: .reverse) private var requests: [PurchaseRequest]
    @Query(sort: \BudgetCategory.name) private var categories: [BudgetCategory]
    @State private var adding = false
    @State private var editing: PurchaseRequest?

    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var season: Int { shared?.activeSeason ?? 2026 }
    private var seasonRequests: [PurchaseRequest] { requests.filter { $0.season == season } }
    private var open: [PurchaseRequest] { seasonRequests.filter(\.isOpen) }
    private var submitted: [PurchaseRequest] { seasonRequests.filter { $0.statusValue == .submitted } }

    var body: some View {
        ScrollView {
            if canCoordinate {
                VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                    header
                    RequestGroup(title: "Needs approval", status: .submitted, requests: seasonRequests,
                                 categories: categories, select: { editing = $0 })
                    RequestGroup(title: "Approved", status: .approved, requests: seasonRequests,
                                 categories: categories, select: { editing = $0 })
                    RequestGroup(title: "Ordered", status: .ordered, requests: seasonRequests,
                                 categories: categories, select: { editing = $0 })
                    RequestGroup(title: "Draft", status: .draft, requests: seasonRequests,
                                 categories: categories, select: { editing = $0 })
                    RequestGroup(title: "Received", status: .received, requests: seasonRequests,
                                 categories: categories, select: { editing = $0 })
                    RequestGroup(title: "Canceled", status: .canceled, requests: seasonRequests,
                                 categories: categories, select: { editing = $0 })
                    if seasonRequests.isEmpty {
                        ContentUnavailableView("No purchase requests",
                                               systemImage: "shippingbox",
                                               description: Text("A request records a planned purchase. Approving it here does not place an order or move money."))
                    }
                    Text("This is a planning record. Orders, payments and receipts happen through the team’s authorized channels; the app never places an order or stores payment details.")
                        .font(.caption)
                        .foregroundStyle(DS.Color.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, DS.Spacing.xl)
                .padding(.top, DS.Spacing.lg)
                .padding(.bottom, DS.Spacing.xxl)
            } else {
                ContentUnavailableView("Procurement is restricted",
                                       systemImage: "lock.shield",
                                       description: Text("Only coordinators (administrators, coaches and mentors) can read or change purchase requests. You can still view and edit the part plan."))
                    .padding(.top, DS.Spacing.xxl)
            }
        }
        .background(DS.Color.canvas)
        .navigationTitle("Procurement")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if canCoordinate {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("New request", systemImage: "plus") { adding = true }
                    ShareLink(item: csv) {
                        Label("Export requests", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .sheet(isPresented: $adding) {
            NavigationStack { PurchaseEditor() }
        }
        .sheet(item: $editing) { request in
            NavigationStack { PurchaseEditor(request: request) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            ConsolePageHeader(eyebrow: "Season \(season) · open requests", title: "Procurement",
                              detail: "\(submitted.count) awaiting approval · \(open.count) open") {
                ConsoleStatus(title: OperationsMath.money(OperationsMath.openPurchaseCents(open)),
                              tone: submitted.isEmpty ? DS.Color.ink : DS.Color.signal)
            }
            Text("Estimated value of everything still open. Approved commitments are also visible in Finance; receiving a request can record the matching expense once.")
                .font(.footnote)
                .foregroundStyle(DS.Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var csv: String {
        var rows: [[String]] = [["created", "title", "vendor", "status", "estimated_cents", "category", "requested_by", "approved_by"]]
        for request in seasonRequests {
            rows.append([
                ISO8601DateFormatter().string(from: request.created),
                request.title,
                request.vendor,
                request.statusValue.rawValue,
                String(request.estimatedCents),
                categories.first { $0.id == request.categoryID }?.name ?? "",
                request.requestedBy,
                request.approvedBy ?? ""
            ])
        }
        return rows.map { $0.map(CSVExporter.escape).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }
}

private struct RequestGroup: View {
    let title: String
    let status: PurchaseStatus
    let requests: [PurchaseRequest]
    let categories: [BudgetCategory]
    let select: (PurchaseRequest) -> Void

    private var rows: [PurchaseRequest] {
        requests.filter { $0.statusValue == status }
    }

    var body: some View {
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ConsoleRule()
                HStack {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(DS.Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Text("\(rows.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(DS.Color.muted)
                }
                .padding(.vertical, DS.Spacing.sm)
                ForEach(rows) { request in
                    Button {
                        select(request)
                    } label: {
                        HStack(alignment: .top, spacing: DS.Spacing.md) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(request.title)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(status == .canceled ? DS.Color.muted : DS.Color.ink)
                                    .strikethrough(status == .canceled)
                                HStack(spacing: DS.Spacing.xs) {
                                    if !request.vendor.trimmed.isEmpty { Text(request.vendor) }
                                    if let category = categories.first(where: { $0.id == request.categoryID }) {
                                        Text("· \(category.name)")
                                    }
                                    if request.expenseID != nil { Text("· Expense recorded") }
                                }
                                .font(.caption)
                                .foregroundStyle(DS.Color.muted)
                            }
                            Spacer(minLength: DS.Spacing.sm)
                            Text(OperationsMath.money(request.estimatedCents))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(DS.Color.ink)
                        }
                        .padding(.vertical, DS.Spacing.md)
                        .frame(minHeight: DS.Control.minimum)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    ConsoleRule()
                }
            }
        }
    }
}

// MARK: - Purchase editor

struct PurchaseEditor: View {
    var request: PurchaseRequest?
    @Environment(\.modelContext) private var context
    @Environment(\.teamWorkspace) private var shared
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthenticationViewModel.self) private var auth
    @Query(sort: \BudgetCategory.name) private var categories: [BudgetCategory]

    @State private var title = ""
    @State private var vendor = ""
    @State private var amount = ""
    @State private var status: PurchaseStatus
    @State private var categoryID: UUID?
    @State private var notes = ""
    @State private var error: String?
    @State private var confirmingDelete = false
    @State private var expenseNote: String?
    @State private var pickingCatalog = false

    init(request: PurchaseRequest? = nil) {
        self.request = request
        _status = State(initialValue: request?.statusValue ?? .submitted)
    }

    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var parsedAmount: Int? { OperationsMath.cents(from: amount) }
    private var targetSeason: Int { request?.season ?? shared?.activeSeason ?? 2026 }
    private var seasonCategories: [BudgetCategory] {
        categories.filter { $0.season == targetSeason }
    }

    var body: some View {
        Form {
            Section("Request") {
                Button("Choose from parts catalog", systemImage: "square.grid.2x2") {
                    pickingCatalog = true
                }
                .disabled(!canCoordinate)
                TextField("What is needed", text: $title)
                    .disabled(!canCoordinate)
                TextField("Vendor", text: $vendor)
                    .disabled(!canCoordinate)
                TextField("Estimated total (USD)", text: $amount)
                    .keyboardType(.decimalPad)
                    .disabled(!canCoordinate)
                Picker("Status", selection: $status) {
                    ForEach(PurchaseStatus.allCases) { Text($0.label).tag($0) }
                }
                .disabled(!canCoordinate || request?.expenseID != nil)
                if request?.expenseID != nil {
                    Text("Status is fixed because a received expense is linked to this request.")
                        .font(.footnote).foregroundStyle(DS.Color.muted)
                }
                Picker("Budget category", selection: $categoryID) {
                    Text("Uncategorized").tag(nil as UUID?)
                    ForEach(seasonCategories) { category in
                        Text(category.name).tag(Optional(category.id))
                    }
                    if let categoryID, !seasonCategories.contains(where: { $0.id == categoryID }) {
                        Text("Previous category").tag(Optional(categoryID))
                    }
                }
                TextField("Notes, quote reference or link", text: $notes, axis: .vertical).lineLimit(2...5)
                    .disabled(!canCoordinate)
            }
            if !canCoordinate {
                Section {
                    Text("Only coordinators (administrators, coaches and mentors) can read or change purchase requests.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            if let request, request.expenseID != nil {
                Section("Finance") {
                    Label("Expense recorded from this request", systemImage: "checkmark.circle")
                        .foregroundStyle(DS.Color.mint)
                }
            } else if request != nil, canCoordinate {
                Section("Finance") {
                    Button("Record received expense", systemImage: "banknote") { recordExpense() }
                        .disabled(!canRecordExpense)
                    Text(canRecordExpense
                         ? "Creates one paid expense for the estimated total and marks this request received. It cannot be repeated from this request."
                         : "Approve or order this request before recording its received expense. A submitted request has no budget effect yet.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            if let expenseNote {
                Section { Text(expenseNote).font(.footnote).foregroundStyle(DS.Color.muted) }
            }
            FormSaveError(message: error)
            if request != nil, canCoordinate {
                Section {
                    Button("Delete request", role: .destructive) { confirmingDelete = true }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(DS.Color.canvas)
        .navigationTitle(request == nil ? "New Purchase Request" : "Purchase Request")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!canCoordinate || title.trimmed.isEmpty || !(parsedAmount.map { $0 > 0 } ?? false))
            }
        }
        .onAppear(perform: populate)
        .sheet(isPresented: $pickingCatalog) {
            PartsCatalogPicker { part in applyCatalog(part) }
        }
        .confirmationDialog("Delete this request?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The planning record is removed. A recorded expense, if any, stays in Finance.")
        }
    }

    private func populate() {
        guard let request else { return }
        title = request.title
        vendor = request.vendor
        amount = request.estimatedCents == 0 ? "" : OperationsMath.plainMoney(request.estimatedCents)
        status = request.statusValue
        categoryID = request.categoryID
        notes = request.notes
    }

    private func applyCatalog(_ part: CatalogPart) {
        title = String(part.name.prefix(200))
        vendor = part.vendor
        amount = OperationsMath.plainMoney(part.estimatedCents)
        let reference = PartsCatalog.purchaseNote(for: part)
        if !notes.contains(reference) {
            notes = notes.trimmed.isEmpty ? reference : notes.trimmed + "\n" + reference
        }
        error = nil
    }

    private func save() {
        guard canCoordinate else {
            error = "Only a coordinator (administrator, coach or mentor) can change purchase requests."
            return
        }
        guard let user = auth.currentUser else {
            error = "Sign in again before saving a request."
            return
        }
        guard let cents = parsedAmount, cents > 0 else {
            error = "Enter an estimated total greater than zero."
            return
        }
        let resolvedStatus = status
        let row = request ?? PurchaseRequest(title: title.trimmed, requestedBy: user.id,
                                              season: shared?.activeSeason ?? 2026)
        if request == nil { context.insert(row) }
        row.title = title.trimmed
        row.vendor = vendor.trimmed
        row.estimatedCents = cents
        row.status = resolvedStatus.rawValue
        row.categoryID = categoryID
        row.notes = notes.trimmed
        row.requestedBy = request?.requestedBy ?? user.id
        row.season = request?.season ?? shared?.activeSeason ?? 2026
        if [.approved, .ordered, .received].contains(resolvedStatus) {
            let previouslyApproved = request.map { [.approved, .ordered, .received].contains($0.statusValue) } ?? false
            row.approvedBy = previouslyApproved ? (request?.approvedBy ?? user.id) : user.id
        } else {
            row.approvedBy = nil
        }
        row.updatedAt = .now
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t save this request. Your text is still here."
        }
    }

    private var canRecordExpense: Bool {
        guard let request, request.expenseID == nil, request.estimatedCents > 0 else { return false }
        return [.approved, .ordered, .received].contains(request.statusValue)
    }

    private func recordExpense() {
        guard let request, let user = auth.currentUser, canCoordinate else { return }
        guard request.expenseID == nil else {
            expenseNote = "This request already has a recorded expense."
            return
        }
        guard [.approved, .ordered, .received].contains(request.statusValue) else {
            expenseNote = "Approve or order this request before recording the expense."
            return
        }
        guard request.estimatedCents > 0 else {
            expenseNote = "Add an estimated total before recording an expense."
            return
        }
        // Reuse the request UUID as the ledger UUID. A retry therefore targets
        // the same finance document instead of creating a second expense; the
        // two documents are still written by the outbox separately, so this
        // narrows the duplicate window without pretending to be a transaction.
        let entry = FinanceEntry(id: request.id,
                                 amountCents: request.estimatedCents,
                                 paidCents: request.estimatedCents,
                                 categoryID: request.categoryID,
                                 vendor: request.vendor,
                                 purpose: request.title,
                                 status: .paid,
                                 requestedBy: request.requestedBy,
                                 approvedBy: request.approvedBy ?? user.id,
                                 season: request.season)
        context.insert(entry)
        request.expenseID = entry.id
        request.approvedBy = request.approvedBy ?? user.id
        request.status = PurchaseStatus.received.rawValue
        request.updatedAt = .now
        do {
            try saveWorkspace(context, in: shared)
            status = .received
            expenseNote = "Expense recorded in Finance."
        } catch {
            context.rollback()
            self.error = "Couldn’t record the expense. The request was left unchanged."
        }
    }

    private func delete() {
        guard let request, canCoordinate else { return }
        context.delete(request)
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t delete this request. Try again."
        }
    }
}

// MARK: - Part plan

struct PartPlanView: View {
    @Environment(\.teamWorkspace) private var shared
    @Query(sort: \PartPlanLine.partName) private var lines: [PartPlanLine]
    @State private var adding = false
    @State private var editing: PartPlanLine?

    private var canEdit: Bool { shared?.team.canEdit ?? false }
    private var shortages: [PartPlanLine] { lines.filter { $0.shortage > 0 } }
    private var revisions: [String] {
        Array(Set(lines.map { $0.robotRevision.trimmed })).sorted()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                ConsolePageHeader(eyebrow: "Parts plan", title: "Build list",
                                  detail: "What the current robot needs against what the team already has.") {
                    ConsoleStatus(title: "\(shortages.count) short",
                                  tone: shortages.isEmpty ? DS.Color.mint : DS.Color.signal)
                }
                metrics
                if lines.isEmpty {
                    ContentUnavailableView("No part plan yet",
                                           systemImage: "square.stack.3d.up",
                                           description: Text("Add the parts the robot actually needs. This is a plan, not an automatic reservation of inventory."))
                }
                ForEach(revisions, id: \.self) { revision in
                    revisionSection(revision)
                }
                Text("On-hand counts are typed by the team and are not live inventory reservations. Shortage cost uses the entered unit cost in USD.")
                    .font(.caption)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, DS.Spacing.xl)
            .padding(.top, DS.Spacing.lg)
            .padding(.bottom, DS.Spacing.xxl)
        }
        .background(DS.Color.canvas)
        .navigationTitle("Part Plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add part", systemImage: "plus") { adding = true }
                    .disabled(!canEdit)
            }
        }
        .sheet(isPresented: $adding) { NavigationStack { PartPlanEditor() } }
        .sheet(item: $editing) { line in NavigationStack { PartPlanEditor(line: line) } }
    }

    private var metrics: some View {
        LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading),
                            GridItem(.flexible(), alignment: .leading)],
                  spacing: DS.Spacing.lg) {
            ConsoleMetric(label: "Lines", value: "\(lines.count)")
            ConsoleMetric(label: "Units short", value: "\(shortages.reduce(0) { $0 + $1.shortage })")
            ConsoleMetric(label: "Estimated to fill", value: OperationsMath.money(OperationsMath.totalShortageCents(shortages)))
            ConsoleMetric(label: "Revisions", value: "\(max(0, revisions.count))")
        }
    }

    private func revisionSection(_ revision: String) -> some View {
        let rows = lines.filter { $0.robotRevision.trimmed == revision }
        let shortage = rows.reduce(0) { $0 + $1.shortage }
        return VStack(alignment: .leading, spacing: 0) {
            ConsoleRule()
            HStack {
                Text(revision.isEmpty ? "Revision not set" : revision)
                    .font(.headline)
                    .foregroundStyle(DS.Color.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(shortage == 0 ? "Complete" : "\(shortage) short")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(shortage == 0 ? DS.Color.mint : DS.Color.signal)
            }
            .padding(.vertical, DS.Spacing.sm)
            ForEach(rows) { line in
                Button {
                    editing = line
                } label: {
                    HStack(alignment: .top, spacing: DS.Spacing.md) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(line.partName)
                                .font(.body.weight(.medium))
                                .foregroundStyle(DS.Color.ink)
                            Text([line.partNumber.trimmed.isEmpty ? nil : line.partNumber,
                                  "\(line.requiredCount) required",
                                  "\(line.onHandCount) on hand",
                                  line.supplier.trimmed.isEmpty ? nil : line.supplier]
                                    .compactMap { $0 }.joined(separator: " · "))
                                .font(.caption)
                                .foregroundStyle(DS.Color.muted)
                        }
                        Spacer(minLength: DS.Spacing.sm)
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(line.shortage == 0 ? "Ready" : "\(line.shortage) short")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(line.shortage == 0 ? DS.Color.mint : DS.Color.signal)
                            if line.shortageCents > 0 {
                                Text(OperationsMath.money(line.shortageCents))
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(DS.Color.muted)
                            }
                        }
                    }
                    .padding(.vertical, DS.Spacing.md)
                    .frame(minHeight: DS.Control.minimum)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                ConsoleRule()
            }
        }
    }
}

struct PartPlanEditor: View {
    var line: PartPlanLine?
    @Environment(\.modelContext) private var context
    @Environment(\.teamWorkspace) private var shared
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthenticationViewModel.self) private var auth

    @State private var revision = ""
    @State private var partName = ""
    @State private var partNumber = ""
    @State private var required = "1"
    @State private var onHand = "0"
    @State private var unit = ""
    @State private var supplier = ""
    @State private var notes = ""
    @State private var error: String?
    @State private var requestNote: String?
    @State private var confirmingDelete = false
    @State private var pickingCatalog = false

    private var canEdit: Bool { shared?.team.canEdit ?? false }
    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var parsedRequired: Int? { Int(required.trimmed) }
    private var parsedOnHand: Int? { Int(onHand.trimmed) }
    private var parsedUnitCents: Int? {
        let text = unit.trimmed
        return text.isEmpty ? 0 : OperationsMath.cents(from: text)
    }
    private var requiredCount: Int { max(0, parsedRequired ?? 0) }
    private var onHandCount: Int { max(0, parsedOnHand ?? 0) }
    private var unitCents: Int { parsedUnitCents ?? 0 }
    private var shortage: Int { OperationsMath.shortage(required: requiredCount, onHand: onHandCount) }
    private var canSave: Bool {
        guard canEdit, !partName.trimmed.isEmpty,
              let parsedRequired, (0...99_999).contains(parsedRequired),
              let parsedOnHand, (0...99_999).contains(parsedOnHand),
              parsedUnitCents != nil else { return false }
        return true
    }

    var body: some View {
        Form {
            Section("Part") {
                Button("Choose from parts catalog", systemImage: "square.grid.2x2") {
                    pickingCatalog = true
                }
                TextField("Part name", text: $partName)
                TextField("Part number", text: $partNumber)
                TextField("Robot revision", text: $revision)
                TextField("Supplier", text: $supplier)
            }
            Section("Plan and stock") {
                TextField("Required", text: $required).keyboardType(.numberPad)
                TextField("On hand", text: $onHand).keyboardType(.numberPad)
                TextField("Unit cost (USD)", text: $unit).keyboardType(.decimalPad)
                LabeledContent("Shortage", value: shortage == 0 ? "None" : "\(shortage) units")
                LabeledContent("Estimated to fill", value: OperationsMath.money(OperationsMath.shortageCents(required: requiredCount,
                                                                                                                onHand: onHandCount,
                                                                                                                unitCents: unitCents)))
            }
            Section("Notes") {
                TextField("Notes or alternate part", text: $notes, axis: .vertical).lineLimit(2...5)
            }
            if let line, line.shortage > 0, canCoordinate {
                Section("Procurement") {
                    Button("Create purchase request", systemImage: "cart.badge.plus") { createRequest(line) }
                        .disabled(requestNote != nil)
                    if let requestNote {
                        Text(requestNote).font(.footnote).foregroundStyle(DS.Color.muted)
                    } else {
                        Text("Creates a request for the saved shortage of \(line.shortage) units at the saved unit cost. A coordinator still decides whether to approve it.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            FormSaveError(message: error)
            if line != nil, canEdit {
                Section {
                    Button("Delete line", role: .destructive) { confirmingDelete = true }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(DS.Color.canvas)
        .navigationTitle(line == nil ? "New Part" : "Part Plan Line")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!canSave)
            }
        }
        .onAppear {
            guard let line else {
                revision = shared?.activeSeason.map { "Season \($0) build" } ?? ""
                return
            }
            revision = line.robotRevision
            partName = line.partName
            partNumber = line.partNumber
            required = String(line.requiredCount)
            onHand = String(line.onHandCount)
            unit = line.unitCents == 0 ? "" : OperationsMath.plainMoney(line.unitCents)
            supplier = line.supplier
            notes = line.notes
        }
        .sheet(isPresented: $pickingCatalog) {
            PartsCatalogPicker { part in applyCatalog(part) }
        }
        .confirmationDialog("Delete this part?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        }
    }

    private func applyCatalog(_ part: CatalogPart) {
        partName = part.name
        partNumber = PartsCatalog.partNumber(for: part)
        supplier = part.vendor
        if unit.trimmed.isEmpty || unitCents == 0 {
            unit = OperationsMath.plainMoney(part.estimatedCents)
        }
        error = nil
    }

    private func save() {
        guard canEdit else {
            error = "Only an administrator, coach, mentor, member or scout can change the part plan."
            return
        }
        guard let requiredValue = parsedRequired, (0...99_999).contains(requiredValue),
              let onHandValue = parsedOnHand, (0...99_999).contains(onHandValue),
              let unitValue = parsedUnitCents else {
            error = "Enter whole numbers for required and on-hand counts, and a valid USD unit cost with up to two decimal places."
            return
        }
        let row = line ?? PartPlanLine(partName: partName.trimmed)
        if line == nil { context.insert(row) }
        row.robotRevision = revision.trimmed
        row.partName = partName.trimmed
        row.partNumber = partNumber.trimmed
        row.requiredCount = requiredValue
        row.onHandCount = onHandValue
        row.unitCents = unitValue
        row.supplier = supplier.trimmed
        row.notes = notes.trimmed
        row.updatedAt = .now
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t save this part. Your text is still here."
        }
    }

    private func createRequest(_ line: PartPlanLine) {
        guard canCoordinate, let user = auth.currentUser else { return }
        let units = line.shortage
        guard units > 0 else { return }
        let request = PurchaseRequest(title: "\(line.partName) × \(units)",
                                      vendor: line.supplier,
                                      estimatedCents: OperationsMath.shortageCents(required: line.requiredCount,
                                                                                    onHand: line.onHandCount,
                                                                                    unitCents: line.unitCents),
                                      status: .submitted,
                                      requestedBy: user.id,
                                      season: shared?.activeSeason ?? 2026,
                                      notes: "From part plan\(line.robotRevision.trimmed.isEmpty ? "" : " · \(line.robotRevision)")")
        context.insert(request)
        do {
            try saveWorkspace(context, in: shared)
            requestNote = "Request created. It appears under Procurement."
        } catch {
            context.rollback()
            self.error = "Couldn’t create the request. Try again."
        }
    }

    private func delete() {
        guard let line, canEdit else { return }
        context.delete(line)
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t delete this part. Try again."
        }
    }
}
