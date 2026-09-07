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

    // MARK: - Series

    @Test("Siblings are the loaded entries sharing a seriesID")
    func siblings() {
        let (viewModel, _, _) = makeViewModel()
        let seriesID = UUID()
        let first = TestSupport.expense("Gym", TestSupport.date(2024, 1, 1), 5, seriesID: seriesID)
        let second = TestSupport.expense("Gym", TestSupport.date(2024, 1, 2), 5, seriesID: seriesID)
        let unrelated = TestSupport.expense("Lunch", TestSupport.date(2024, 1, 3), 10)
        viewModel.expenses = [first, second, unrelated]

        #expect(viewModel.siblings(of: first).count == 2)
        #expect(viewModel.siblings(of: unrelated).count == 1)
    }

    @Test("Deleting a series routes every sibling to the repository")
    func deleteSeries() {
        let (viewModel, repository, _) = makeViewModel()
        let seriesID = UUID()
        let first = TestSupport.expense("Gym", TestSupport.date(2024, 1, 1), 5, seriesID: seriesID)
        let second = TestSupport.expense("Gym", TestSupport.date(2024, 1, 2), 5, seriesID: seriesID)
        let unrelated = TestSupport.expense("Lunch", TestSupport.date(2024, 1, 3), 10)
        viewModel.expenses = [first, second, unrelated]

        viewModel.deleteSeries(of: first)

        #expect(repository.deleted.count == 2)
        #expect(repository.deleted.contains(where: { $0 === second }))
        #expect(repository.deleted.contains(where: { $0 === unrelated }) == false)
        #expect(viewModel.expenseToDelete == nil)
    }

    @Test("Applying a series edit propagates shared fields but not dates")
    func applySeriesEdit() {
        let (viewModel, _, _) = makeViewModel()
        let seriesID = UUID()
        let source = TestSupport.expense("Gym", TestSupport.date(2024, 1, 1), 5, seriesID: seriesID)
        let sibling = TestSupport.expense("Gym", TestSupport.date(2024, 1, 2), 5, seriesID: seriesID)
        viewModel.expenses = [source, sibling]

        source.name = "Yoga"
        source.value = 9
        source.isIncome = true
        viewModel.applySeriesEdit(from: source)

        #expect(sibling.displayName == "Yoga")
        #expect(sibling.amount == 9)
        #expect(sibling.kind == .income)
        #expect(sibling.day == TestSupport.date(2024, 1, 2))
    }

    @Test("Delete requests route series entries to the scope dialog")
    func requestDeleteRouting() {
        let (viewModel, _, _) = makeViewModel()
        let standalone = TestSupport.expense("Lunch", TestSupport.date(2024, 1, 1), 10)

        viewModel.requestDelete(standalone)
        #expect(viewModel.showAlertBeforeDeleting == true)
        #expect(viewModel.showSeriesDeleteOptions == false)

        let linked = TestSupport.expense("Gym", TestSupport.date(2024, 1, 1), 5, seriesID: UUID())
        viewModel.showAlertBeforeDeleting = false
        viewModel.requestDelete(linked)

        #expect(viewModel.showSeriesDeleteOptions == true)
        #expect(viewModel.showAlertBeforeDeleting == false)
        #expect(viewModel.expenseToDelete === linked)
    }

    // MARK: - Totals

    @Test("Net totals offset income against expenses")
    func netTotals() {
        let (viewModel, _, _) = makeViewModel()
        let entries = [
            TestSupport.income("Salary", TestSupport.date(2024, 1, 1), 2_000),
            TestSupport.expense("Rent", TestSupport.date(2024, 1, 2), 800),
        ]
        viewModel.expenses = entries

        #expect(viewModel.netTotal(for: entries) == 1_200)
        #expect(viewModel.totalExpense(for: 2024) == 1_200)
        #expect(viewModel.totalExpense(for: 1, in: 2024) == 1_200)
    }

    @Test("A month spending more than it earns nets negative")
    func negativeNetTotal() {
        let (viewModel, _, _) = makeViewModel()
        let entries = [
            TestSupport.income("Salary", TestSupport.date(2024, 1, 1), 100),
            TestSupport.expense("Rent", TestSupport.date(2024, 1, 2), 250),
        ]
        viewModel.expenses = entries

        #expect(viewModel.netTotal(for: entries) == -150)
    }

    // MARK: - Reminders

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
