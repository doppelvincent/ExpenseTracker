//
//  ExpenseTrackerViewModel.swift
//  ExpenseTracker
//

import Foundation
import SwiftData
import UserNotifications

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

    private let modelContext: ModelContext
    static let monthLabels = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    var filteredExpenses: [Expense] {
        if let selectedYear {
            return expenses.filter { Calendar.current.component(.year, from: $0.date) == selectedYear }
        }
        return expenses
    }

    var availableYears: [Int] {
        let years = expenses.map { Calendar.current.component(.year, from: $0.date) }
        return Array(Set(years)).sorted()
    }

    func totalExpense(for month: Int, in year: Int?) -> Double {
        expenses
            .filter { expense in
                let expenseMonth = Calendar.current.component(.month, from: expense.date)
                let expenseYear = Calendar.current.component(.year, from: expense.date)
                return expenseMonth == month && (year == nil || expenseYear == year)
            }
            .reduce(0) { $0 + $1.value }
    }

    func totalExpense(for year: Int) -> Double {
        expenses
            .filter { Calendar.current.component(.year, from: $0.date) == year }
            .reduce(0) { $0 + $1.value }
    }

    func maxTotalExpense(for year: Int) -> Double {
        (1...12).map { totalExpense(for: $0, in: year) }.max() ?? 0
    }

    func groupExpensesByMonth(_ expenses: [Expense]) -> [(key: String, value: [Expense])] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM yyyy"

        let grouped = Dictionary(grouping: expenses) { expense -> Date in
            let components = Calendar.current.dateComponents([.year, .month], from: expense.date)
            return Calendar.current.date(from: components) ?? expense.date
        }

        return grouped.sorted { $0.key < $1.key }.map { (date, expenses) in
            (key: dateFormatter.string(from: date), value: expenses)
        }
    }

    func totalFormatted(for expenses: [Expense]) -> String {
        let total = expenses.reduce(0) { $0 + $1.value }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        return formatter.string(from: NSNumber(value: total)) ?? "€0.00"
    }

    func deleteExpense(_ expense: Expense) {
        modelContext.delete(expense)
        expenseToDelete = nil
    }

    func checkPendingNotification() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { [weak self] requests in
            guard let self else { return }
            if let request = requests.first(where: { $0.identifier == "expenseReminder" }),
               let trigger = request.trigger as? UNCalendarNotificationTrigger {
                let dateComponents = trigger.dateComponents
                DispatchQueue.main.async {
                    self.isNotificationSet = true
                    if let hour = dateComponents.hour, let minute = dateComponents.minute {
                        let calendar = Calendar.current
                        if let updatedTime = calendar.date(
                            bySettingHour: hour,
                            minute: minute,
                            second: 0,
                            of: Date()
                        ) {
                            self.selectedAlertTime = updatedTime
                        }
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.isNotificationSet = false
                    self.selectedAlertTime = Date()
                }
            }
        }
    }

    func removeReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["expenseReminder"])
        isNotificationSet = false
    }
}
