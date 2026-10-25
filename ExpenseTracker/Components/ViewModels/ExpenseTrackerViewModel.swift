//
//  ExpenseTrackerViewModel.swift
//  ExpenseTracker
//

import Foundation

@MainActor
@Observable
final class ExpenseTrackerViewModel {
    var expenses: [Expense] = []
    var selectedYear: Int?
    var isNotificationSet = false
    var showAlertDatePicker = false
    var selectedAlertTime: Date = Date()
    var isShowingItemSheet = false
    var expenseToEdit: Expense?
    var showAlertBeforeDeleting = false
    /// Shown instead of the plain delete alert when the entry is part of a series.
    var showSeriesDeleteOptions = false
    var expenseToDelete: Expense?

    private let repository: ExpenseRepository
    private let reminderService: ReminderScheduling
    private let currencyFormatter: CurrencyFormatter

    init(
        repository: ExpenseRepository,
        reminderService: ReminderScheduling,
        currencyFormatter: CurrencyFormatter = CurrencyFormatter()
    ) {
        self.repository = repository
        self.reminderService = reminderService
        self.currencyFormatter = currencyFormatter
    }

    private var statistics: ExpenseStatistics {
        ExpenseStatistics(expenses: expenses)
    }

    // MARK: - Derived Data

    var filteredExpenses: [Expense] {
        statistics.filtered(byYear: selectedYear)
    }

    var availableYears: [Int] {
        statistics.availableYears
    }

    func totalExpense(for month: Int, in year: Int?) -> Double {
        statistics.total(forMonth: month, in: year)
    }

    func totalExpense(for year: Int) -> Double {
        statistics.total(forYear: year)
    }

    func maxTotalExpense(for year: Int) -> Double {
        statistics.maxMonthlyTotal(inYear: year)
    }

    func groupExpensesByMonth(_ expenses: [Expense]) -> [MonthGroup] {
        ExpenseStatistics(expenses: expenses).groupedByMonth()
    }

    /// Net cash flow of a collection: income minus expenses.
    func netTotal(for expenses: [Expense]) -> Double {
        ExpenseStatistics.total(of: expenses)
    }

    func totalFormatted(for expenses: [Expense]) -> String {
        currencyFormatter.signedString(from: netTotal(for: expenses))
    }

    // MARK: - Mutations

    func deleteExpense(_ expense: Expense) {
        repository.delete(expense)
        expenseToDelete = nil
    }

    func deleteExpenses(_ expenses: [Expense]) {
        repository.delete(contentsOf: expenses)
    }

    /// Opens the create sheet, replacing any edit that was in progress so two
    /// covers are never presented at once.
    func presentNewExpenseSheet() {
        expenseToEdit = nil
        isShowingItemSheet = true
    }

    // MARK: - Series

    /// Every loaded entry that belongs to the same generated series, including
    /// `expense` itself. Standalone entries have no siblings but themselves.
    func siblings(of expense: Expense) -> [Expense] {
        guard let seriesID = expense.seriesID else { return [expense] }
        return expenses.filter { $0.seriesID == seriesID }
    }

    /// Propagates the shared fields of `expense` (everything but the date) to
    /// the rest of its series.
    func applySeriesEdit(from expense: Expense) {
        for sibling in siblings(of: expense) where sibling !== expense {
            sibling.applySeriesFields(from: expense)
        }
    }

    func deleteSeries(of expense: Expense) {
        repository.delete(contentsOf: siblings(of: expense))
        expenseToDelete = nil
    }

    /// Routes a delete request to the right confirmation: series entries get a
    /// scope choice, standalone entries the plain alert.
    func requestDelete(_ expense: Expense) {
        expenseToDelete = expense
        if expense.belongsToSeries {
            showSeriesDeleteOptions = true
        } else {
            showAlertBeforeDeleting = true
        }
    }

    // MARK: - Reminders

    /// Syncs `isNotificationSet` / `selectedAlertTime` with the scheduled reminder.
    func refreshReminderState() async {
        if let time = await reminderService.pendingReminderTime() {
            isNotificationSet = true
            selectedAlertTime = time
        } else {
            isNotificationSet = false
            selectedAlertTime = Date()
        }
    }

    func scheduleReminder(at time: Date) async {
        let scheduled = await reminderService.scheduleReminder(at: time)
        isNotificationSet = scheduled
    }

    func removeReminder() async {
        await reminderService.removeReminder()
        isNotificationSet = false
    }
}
