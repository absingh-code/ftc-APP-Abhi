import Foundation
import SwiftData

// Team operations records. Money is stored as integer cents; every total in the
// UI is derived from these values with `OperationsMath`, never from a cached
// running total. New records travel through `SharedRecord` like every other
// workspace record, so the offline outbox and revision checks still apply.

enum FinanceKind: String, Codable, CaseIterable, Identifiable {
    case expense, income
    var id: String { rawValue }
    var label: String { self == .expense ? "Expense" : "Income" }
}

enum FinanceStatus: String, Codable, CaseIterable, Identifiable {
    case submitted, approved, paid, canceled, received
    var id: String { rawValue }

    var label: String {
        switch self {
        case .submitted: "Submitted"
        case .approved: "Approved"
        case .paid: "Paid"
        case .canceled: "Canceled"
        case .received: "Received"
        }
    }

    static func options(for kind: FinanceKind) -> [FinanceStatus] {
        kind == .expense ? [.submitted, .approved, .paid, .canceled] : [.submitted, .received, .canceled]
    }
}

enum PurchaseStatus: String, Codable, CaseIterable, Identifiable {
    case draft, submitted, approved, ordered, received, canceled
    var id: String { rawValue }

    var label: String {
        switch self {
        case .draft: "Draft"
        case .submitted: "Needs approval"
        case .approved: "Approved"
        case .ordered: "Ordered"
        case .received: "Received"
        case .canceled: "Canceled"
        }
    }

    var isOpen: Bool { self != .received && self != .canceled }
}

@Model
final class BudgetCategory {
    @Attribute(.unique) var id: UUID
    var name: String
    var plannedCents: Int
    var season: Int
    var created: Date
    @Attribute(originalName: "updated") var updatedAt: Date

    init(id: UUID = UUID(), name: String, plannedCents: Int = 0, season: Int = 2026,
         created: Date = .now, updated: Date = .now) {
        self.id = id
        self.name = name
        self.plannedCents = plannedCents
        self.season = season
        self.created = created
        self.updatedAt = updated
    }

    var updated: Date {
        get { updatedAt }
        set { updatedAt = newValue }
    }
}

@Model
final class FinanceEntry {
    @Attribute(.unique) var id: UUID
    var kind: String
    var amountCents: Int
    var paidCents: Int
    var date: Date
    var categoryID: UUID?
    var vendor: String
    var purpose: String
    var status: String
    var requestedBy: String
    var approvedBy: String?
    var season: Int
    var created: Date
    @Attribute(originalName: "updated") var updatedAt: Date

    init(id: UUID = UUID(), kind: FinanceKind = .expense, amountCents: Int, paidCents: Int = 0,
         date: Date = .now, categoryID: UUID? = nil, vendor: String = "", purpose: String = "",
         status: FinanceStatus = .submitted, requestedBy: String, approvedBy: String? = nil,
         season: Int = 2026, created: Date = .now, updated: Date = .now) {
        self.id = id
        self.kind = kind.rawValue
        self.amountCents = amountCents
        self.paidCents = paidCents
        self.date = date
        self.categoryID = categoryID
        self.vendor = vendor
        self.purpose = purpose
        self.status = status.rawValue
        self.requestedBy = requestedBy
        self.approvedBy = approvedBy
        self.season = season
        self.created = created
        self.updatedAt = updated
    }

    var updated: Date {
        get { updatedAt }
        set { updatedAt = newValue }
    }

    var kindValue: FinanceKind { FinanceKind(rawValue: kind) ?? .expense }
    var statusValue: FinanceStatus { FinanceStatus(rawValue: status) ?? .submitted }
    var outstandingCents: Int {
        let amount = max(0, amountCents)
        return max(0, amount - min(max(paidCents, 0), amount))
    }
}

@Model
final class PurchaseRequest {
    @Attribute(.unique) var id: UUID
    var title: String
    var vendor: String
    var estimatedCents: Int
    var status: String
    var categoryID: UUID?
    var requestedBy: String
    var approvedBy: String?
    var expenseID: UUID?
    var season: Int
    var notes: String
    var created: Date
    @Attribute(originalName: "updated") var updatedAt: Date

    init(id: UUID = UUID(), title: String, vendor: String = "", estimatedCents: Int = 0,
         status: PurchaseStatus = .submitted, categoryID: UUID? = nil, requestedBy: String,
         approvedBy: String? = nil, expenseID: UUID? = nil, season: Int = 2026,
         notes: String = "", created: Date = .now, updated: Date = .now) {
        self.id = id
        self.title = title
        self.vendor = vendor
        self.estimatedCents = estimatedCents
        self.status = status.rawValue
        self.categoryID = categoryID
        self.requestedBy = requestedBy
        self.approvedBy = approvedBy
        self.expenseID = expenseID
        self.season = season
        self.notes = notes
        self.created = created
        self.updatedAt = updated
    }

    var updated: Date {
        get { updatedAt }
        set { updatedAt = newValue }
    }

    var statusValue: PurchaseStatus { PurchaseStatus(rawValue: status) ?? .draft }
    var isOpen: Bool { statusValue.isOpen }
}

@Model
final class PartPlanLine {
    @Attribute(.unique) var id: UUID
    var robotRevision: String
    var partName: String
    var partNumber: String
    var requiredCount: Int
    var onHandCount: Int
    var unitCents: Int
    var supplier: String
    var notes: String
    var created: Date
    @Attribute(originalName: "updated") var updatedAt: Date

    init(id: UUID = UUID(), robotRevision: String = "", partName: String, partNumber: String = "",
         requiredCount: Int = 1, onHandCount: Int = 0, unitCents: Int = 0, supplier: String = "",
         notes: String = "", created: Date = .now, updated: Date = .now) {
        self.id = id
        self.robotRevision = robotRevision
        self.partName = partName
        self.partNumber = partNumber
        self.requiredCount = max(0, requiredCount)
        self.onHandCount = max(0, onHandCount)
        self.unitCents = max(0, unitCents)
        self.supplier = supplier
        self.notes = notes
        self.created = created
        self.updatedAt = updated
    }

    var updated: Date {
        get { updatedAt }
        set { updatedAt = newValue }
    }

    var shortage: Int { max(0, requiredCount - onHandCount) }
    var shortageCents: Int { shortage * unitCents }
}

@Model
final class TeamMeeting {
    @Attribute(.unique) var id: UUID
    var title: String
    var date: Date
    var facilitator: String
    var agenda: String
    var notes: String
    var decisions: String
    var attendance: [String]
    var created: Date
    @Attribute(originalName: "updated") var updatedAt: Date

    init(id: UUID = UUID(), title: String, date: Date = .now, facilitator: String = "",
         agenda: String = "", notes: String = "", decisions: String = "",
         attendance: [String] = [], created: Date = .now, updated: Date = .now) {
        self.id = id
        self.title = title
        self.date = date
        self.facilitator = facilitator
        self.agenda = agenda
        self.notes = notes
        self.decisions = decisions
        self.attendance = attendance
        self.created = created
        self.updatedAt = updated
    }

    var updated: Date {
        get { updatedAt }
        set { updatedAt = newValue }
    }

    var isUpcoming: Bool { date >= Calendar.current.startOfDay(for: .now) }
}
