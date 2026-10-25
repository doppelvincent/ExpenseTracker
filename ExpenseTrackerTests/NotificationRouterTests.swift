//
//  NotificationRouterTests.swift
//  ExpenseTrackerTests
//

import Testing
import Foundation
@testable import ExpenseTracker

@MainActor
@Suite("NotificationRouter")
struct NotificationRouterTests {
    @Test("Tapping the reminder notification marks the add-expense sheet as pending")
    func reminderTapIsPending() {
        let router = NotificationRouter()

        router.handleNotificationTap(identifier: NotificationReminderService.reminderIdentifier)

        #expect(router.hasPendingAddExpense)
    }

    @Test("Other notifications are ignored")
    func otherNotificationIgnored() {
        let router = NotificationRouter()

        router.handleNotificationTap(identifier: "somethingElse")

        #expect(!router.hasPendingAddExpense)
    }

    @Test("A pending tap is consumed exactly once")
    func consumeResets() {
        let router = NotificationRouter()
        router.handleNotificationTap(identifier: NotificationReminderService.reminderIdentifier)

        #expect(router.consumePendingAddExpense())
        #expect(!router.consumePendingAddExpense())
    }

    @Test("Presenting the new-expense sheet cancels an in-progress edit")
    func presentReplacesEdit() {
        let viewModel = ExpenseTrackerViewModel(
            repository: MockExpenseRepository(),
            reminderService: MockReminderService()
        )
        viewModel.expenseToEdit = TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10)

        viewModel.presentNewExpenseSheet()

        #expect(viewModel.isShowingItemSheet)
        #expect(viewModel.expenseToEdit == nil)
    }
}
