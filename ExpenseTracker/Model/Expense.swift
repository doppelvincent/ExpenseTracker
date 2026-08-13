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

    init(name: String?, date: Date?, value: Double?) {
        self.id = UUID()
        self.name = name
        self.date = date
        self.value = value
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
}
