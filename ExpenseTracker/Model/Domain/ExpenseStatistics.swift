//
//  ExpenseStatistics.swift
//  ExpenseTracker
//
//  Pure, stateless calculations over a collection of entries: totals,
//  month grouping and available years. Extracted from the view model so the
//  logic can be unit-tested in isolation (a Calendar can be injected to make
//  results deterministic across time zones).
//
//  Totals are *net* cash flow: income counts positive, expenses negative.
//

import Foundation

struct ExpenseStatistics {
    let expenses: [Expense]
    let calendar: Calendar

    init(expenses: [Expense], calendar: Calendar = .current) {
        self.expenses = expenses
        self.calendar = calendar
    }

    static let monthLabels = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    /// All years for which at least one expense exists, ascending.
    var availableYears: [Int] {
        let years = expenses.compactMap { $0.date.map { calendar.component(.year, from: $0) } }
        return Array(Set(years)).sorted()
    }

    /// Expenses filtered to a single year, or all expenses when `year` is nil.
    func filtered(byYear year: Int?) -> [Expense] {
        guard let year else { return expenses }
        return expenses.filter {
            guard let date = $0.date else { return false }
            return calendar.component(.year, from: date) == year
        }
    }

    /// Net total for a given month (1...12), optionally constrained to a year.
    func total(forMonth month: Int, in year: Int?) -> Double {
        expenses
            .filter { expense in
                guard let date = expense.date else { return false }
                let expenseMonth = calendar.component(.month, from: date)
                let expenseYear = calendar.component(.year, from: date)
                return expenseMonth == month && (year == nil || expenseYear == year)
            }
            .reduce(0) { $0 + $1.signedAmount }
    }

    /// Net total for a given year.
    func total(forYear year: Int) -> Double {
        filtered(byYear: year).reduce(0) { $0 + $1.signedAmount }
    }

    /// The largest single-month total within a year by magnitude, used to scale
    /// charts. Net totals can be negative, so the sign is ignored here.
    func maxMonthlyTotal(inYear year: Int) -> Double {
        (1...12).map { abs(total(forMonth: $0, in: year)) }.max() ?? 0
    }

    /// Expenses grouped by calendar month, sorted chronologically.
    func groupedByMonth() -> [MonthGroup] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"

        let grouped = Dictionary(grouping: expenses) { expense -> Date in
            let date = expense.day
            let components = calendar.dateComponents([.year, .month], from: date)
            return calendar.date(from: components) ?? date
        }

        return grouped
            .sorted { $0.key < $1.key }
            .map { monthStart, expenses in
                MonthGroup(
                    title: formatter.string(from: monthStart),
                    monthStart: monthStart,
                    expenses: expenses
                )
            }
    }

    /// Net cash flow (income minus expenses) of an arbitrary collection.
    static func total(of expenses: [Expense]) -> Double {
        expenses.reduce(0) { $0 + $1.signedAmount }
    }
}
