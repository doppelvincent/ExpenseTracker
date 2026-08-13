//
//  MonthGroup.swift
//  ExpenseTracker
//
//  A set of expenses that fall within the same calendar month, along with the
//  display title (e.g. "March 2025") used as the section header.
//

import Foundation

struct MonthGroup: Identifiable, Hashable {
    /// Display title, e.g. "March 2025".
    let title: String
    /// First day of the month, used for chronological sorting.
    let monthStart: Date
    let expenses: [Expense]

    var id: String { title }
}
