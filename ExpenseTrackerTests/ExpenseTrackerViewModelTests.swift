//
//  ExpenseTrackerViewModelTests.swift
//  ExpenseTrackerTests
//

import Testing
import Foundation
@testable import ExpenseTracker

@MainActor
@Suite("ExpenseTrackerViewModel")
struct ExpenseTrackerViewModelTests {
    private func makeViewModel() -> (ExpenseTrackerViewModel, MockExpenseRepository, MockReminderService) {
        let repository = MockExpenseRepository()
        let reminder = MockReminderService()
        let viewModel = ExpenseTrackerViewModel(repository: repository, reminderService: reminder)
        return (viewModel, repository, reminder)
    }

    @Test("Deleting a single expense routes to the repository and clears selection")
    func deleteSingle() {
        let (viewModel, repository, _) = makeViewModel()
        let expense = TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10)
        viewModel.expenseToDelete = expense

        viewModel.deleteExpense(expense)

        #expect(repository.deleted.count == 1)
        #expect(viewModel.expenseToDelete == nil)
    }

    @Test("Deleting multiple expenses routes each to the repository")
    func deleteMany() {
        let (viewModel, repository, _) = makeViewModel()
        let expenses = [
            TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10),
            TestSupport.expense("b", TestSupport.date(2024, 1, 2), 20),
        ]

        viewModel.deleteExpenses(expenses)

        #expect(repository.deleted.count == 2)
    }

    @Test("Refreshing reminder state reflects a scheduled reminder")
    func refreshReminderSet() async {
        let (viewModel, _, reminder) = makeViewModel()
        reminder.pendingTime = TestSupport.date(2024, 1, 1)

        await viewModel.refreshReminderState()

        #expect(viewModel.isNotificationSet == true)
    }

    @Test("Refreshing reminder state reflects no reminder")
    func refreshReminderUnset() async {
        let (viewModel, _, reminder) = makeViewModel()
        reminder.pendingTime = nil

        await viewModel.refreshReminderState()

        #expect(viewModel.isNotificationSet == false)
    }

    @Test("Scheduling a reminder marks it as set")
    func schedule() async {
        let (viewModel, _, reminder) = makeViewModel()
        reminder.scheduleResult = true

        await viewModel.scheduleReminder(at: TestSupport.date(2024, 1, 1))

        #expect(viewModel.isNotificationSet == true)
        #expect(reminder.scheduledTimes.count == 1)
    }

    @Test("Removing a reminder clears the flag and calls the service")
    func remove() async {
        let (viewModel, _, reminder) = makeViewModel()
        viewModel.isNotificationSet = true

        await viewModel.removeReminder()

        #expect(viewModel.isNotificationSet == false)
        #expect(reminder.removeCallCount == 1)
    }
}
