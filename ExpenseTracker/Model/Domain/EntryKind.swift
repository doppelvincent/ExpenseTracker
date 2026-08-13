//
//  EntryKind.swift
//  ExpenseTracker
//
//  The two kinds of entry the app tracks. This is the single source of truth
//  for how a kind is named and styled, so cells, forms and charts never invent
//  their own icon or colour for "income" and "expense".
//

import SwiftUI

enum EntryKind: String, CaseIterable, Identifiable {
    case expense
    case income

    var id: String { rawValue }

    /// Whether this kind increases the balance.
    var isIncome: Bool {
        self == .income
    }

    /// User-facing name, e.g. for the form's segmented picker.
    var title: String {
        switch self {
        case .expense: return "Expense"
        case .income: return "Income"
        }
    }

    /// SF Symbol shown in the list cell's badge.
    var systemImage: String {
        switch self {
        case .expense: return "arrow.down"
        case .income: return "arrow.up"
        }
    }

    /// Tint used for the badge and the signed amount.
    var color: Color {
        switch self {
        case .expense: return .red
        case .income: return .green
        }
    }

    init(isIncome: Bool) {
        self = isIncome ? .income : .expense
    }
}
