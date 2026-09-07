//
//  Expense.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 14.07.24.
//

import Foundation
import SwiftData

@Model
class Expense : Hashable, Identifiable {
    var id: UUID?
    var name: String?
    var date: Date?
    var value: Double?
    /// `true` for income, `false`/`nil` for an expense. Optional so that rows
    /// written before this property existed migrate automatically.
    var isIncome: Bool?
    /// Shared by every occurrence generated from one repeating entry, so the
    /// series can be edited or deleted as a unit. `nil` for standalone entries.
    var seriesID: UUID?

    init(
        name: String?,
        date: Date?,
        value: Double?,
        isIncome: Bool? = false,
        seriesID: UUID? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.date = date
        self.value = value
        self.isIncome = isIncome
        self.seriesID = seriesID
    }
}

// MARK: - Safe Accessors
//
// The persisted properties are optional to keep the SwiftData schema flexible.
// These non-persisted conveniences give call-sites clean, non-optional values
// without scattering `?? default` throughout the app.

extension Expense {
    /// The expense name, or an empty string when unset.
    var displayName: String {
        name ?? ""
    }

    /// The expense amount, or `0` when unset.
    var amount: Double {
        value ?? 0
    }

    /// The expense date, or the current date when unset.
    var day: Date {
        date ?? Date()
    }

    /// Whether this entry is income. Pre-migration rows count as expenses.
    var isIncomeValue: Bool {
        isIncome ?? false
    }

    /// The entry kind, driving icon, colour and wording throughout the UI.
    var kind: EntryKind {
        EntryKind(isIncome: isIncomeValue)
    }

    /// The amount as a cash flow: positive for income, negative for expenses.
    var signedAmount: Double {
        isIncomeValue ? amount : -amount
    }

    /// Whether this entry belongs to a generated repeating series.
    var belongsToSeries: Bool {
        seriesID != nil
    }

    /// Copies the fields that are shared across a series (everything but the
    /// date, which is what distinguishes one occurrence from the next).
    func applySeriesFields(from other: Expense) {
        name = other.name
        value = other.value
        isIncome = other.isIncome
    }
}
