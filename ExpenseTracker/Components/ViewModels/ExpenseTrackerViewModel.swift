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

    func totalFormatted(for expenses: [Expense]) -> String {
        currencyFormatter.string(from: ExpenseStatistics.total(of: expenses))
    }

    // MARK: - Mutations

    func deleteExpense(_ expense: Expense) {
        repository.delete(expense)
        expenseToDelete = nil
    }

    func deleteExpenses(_ expenses: [Expense]) {
        repository.delete(contentsOf: expenses)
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
