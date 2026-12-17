import Foundation

/// Deterministic, testable arithmetic for the operations screens.
///
/// Money never uses binary floating point: amounts are integer cents and every
/// sum is computed from the raw records each time the view renders. A submitted
/// request has no budget effect. An approved expense reserves its unpaid
/// balance. Only recorded payments reduce the remaining plan. A paid figure is
/// clamped to the approved amount so a typo cannot create a negative
/// commitment. Canceled records are excluded from every total except the
/// ledger history itself.
struct FinanceSummary: Equatable {
    var plannedCents = 0
    var spentCents = 0
    var committedCents = 0
    var incomeCents = 0
    var pendingCents = 0
    var pendingCount = 0

    var remainingCents: Int { plannedCents - spentCents - committedCents }
    var overBudget: Bool { remainingCents < 0 }
}

enum OperationsMath {
    static let maximumCents = 100_000_000

    static func summary(categories: [BudgetCategory], entries: [FinanceEntry]) -> FinanceSummary {
        var result = FinanceSummary()
        result.plannedCents = categories.reduce(0) { total, category in
            total + max(0, category.plannedCents)
        }

        for entry in entries {
            let amount = max(0, entry.amountCents)
            switch entry.kindValue {
            case .income:
                if entry.statusValue == .received {
                    result.incomeCents += amount
                }
            case .expense:
                switch entry.statusValue {
                case .submitted:
                    result.pendingCents += amount
                    result.pendingCount += 1
                case .approved, .paid:
                    let paid = min(max(0, entry.paidCents), amount)
                    result.spentCents += paid
                    result.committedCents += amount - paid
                case .canceled, .received:
                    break
                }
            }
        }
        return result
    }

    static func spentCents(_ categoryID: UUID, entries: [FinanceEntry]) -> Int {
        entries.reduce(0) { total, entry in
            guard entry.categoryID == categoryID, entry.kindValue == .expense,
                  entry.statusValue == .approved || entry.statusValue == .paid else { return total }
            let amount = max(0, entry.amountCents)
            return total + min(max(0, entry.paidCents), amount)
        }
    }

    static func committedCents(_ categoryID: UUID, entries: [FinanceEntry]) -> Int {
        entries.reduce(0) { total, entry in
            guard entry.categoryID == categoryID, entry.kindValue == .expense,
                  entry.statusValue == .approved || entry.statusValue == .paid else { return total }
            return total + entry.outstandingCents
        }
    }

    /// A progress value for a category bar. The bar shows recorded spend plus
    /// approved commitments, which is the money the team has already decided to
    /// use. It is clamped so an over-budget category renders a full bar instead
    /// of an invalid frame.
    static func progress(spent: Int, committed: Int, planned: Int) -> Double {
        guard planned > 0 else { return 0 }
        let used = max(0, spent) + max(0, committed)
        return min(1, max(0, Double(used) / Double(planned)))
    }

    static func shortage(required: Int, onHand: Int) -> Int {
        max(0, required - onHand)
    }

    static func shortageCents(required: Int, onHand: Int, unitCents: Int) -> Int {
        shortage(required: required, onHand: onHand) * max(0, unitCents)
    }

    static func totalShortageCents(_ lines: [PartPlanLine]) -> Int {
        lines.reduce(0) { $0 + max(0, $1.shortageCents) }
    }

    static func openPurchaseCents(_ requests: [PurchaseRequest]) -> Int {
        requests.reduce(0) { total, request in
            guard request.isOpen else { return total }
            return total + max(0, request.estimatedCents)
        }
    }

    /// Parses a typed dollar amount into cents. Accepts `$`, thousands
    /// separators and a decimal point. Rejects negative values, more than two
    /// decimal places (rather than silently truncating), and values above the
    /// workspace limit.
    static func cents(from text: String) -> Int? {
        var clean = text.trimmed
        guard !clean.isEmpty else { return nil }
        clean = clean.replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "USD", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmed
        guard !clean.isEmpty, clean != "-", clean != "." else { return nil }
        if let dot = clean.firstIndex(of: ".") {
            let fraction = clean[clean.index(after: dot)...]
            guard fraction.count <= 2, fraction.allSatisfy(\.isNumber) else { return nil }
        }
        guard clean.allSatisfy({ $0.isNumber || $0 == "." }), let decimal = Decimal(string: clean, locale: Locale(identifier: "en_US_POSIX")),
              decimal >= 0 else { return nil }
        var scaled = decimal * 100
        var rounded = Decimal()
        NSDecimalRound(&rounded, &scaled, 0, .plain)
        guard rounded <= Decimal(maximumCents) else { return nil }
        return Int(NSDecimalNumber(decimal: rounded).int64Value)
    }

    static func money(_ cents: Int) -> String {
        let value = Decimal(cents) / 100
        let fraction = cents % 100 == 0 ? 0 : 2
        return value.formatted(.currency(code: "USD").precision(.fractionLength(fraction)))
    }

    /// Plain dollars-and-cents text for an editable field, without a currency
    /// symbol or grouping separators. Negative values are not used by the
    /// editors, which reject them before saving.
    static func plainMoney(_ cents: Int) -> String {
        let dollars = cents / 100
        let remainder = cents % 100
        return remainder == 0 ? String(dollars) : String(format: "%d.%02d", dollars, remainder)
    }

    static func compactMoney(_ cents: Int) -> String {
        guard cents != 0 else { return money(0) }
        let dollars = Double(cents) / 100
        let sign = dollars < 0 ? "−" : ""
        let magnitude = abs(dollars)
        if magnitude >= 1_000_000 {
            return sign + "$" + String(format: "%.1fM", magnitude / 1_000_000)
        }
        if magnitude >= 1_000 {
            return sign + "$" + String(format: "%.1fK", magnitude / 1_000)
        }
        return money(cents)
    }

    /// A signed value for an entry row. Expenses read as a debit, income as a
    /// credit; the sign is text as well as color so the ledger is readable in
    /// grayscale.
    static func ledgerAmount(_ entry: FinanceEntry) -> String {
        switch entry.kindValue {
        case .expense:
            return "−" + money(max(0, entry.paidCents > 0 ? entry.paidCents : entry.amountCents))
        case .income:
            return "+" + money(max(0, entry.amountCents))
        }
    }
}
