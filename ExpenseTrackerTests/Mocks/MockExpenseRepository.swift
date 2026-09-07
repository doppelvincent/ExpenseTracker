//
//  MockExpenseRepository.swift
//  ExpenseTrackerTests
//

import Foundation
@testable import ExpenseTracker

@MainActor
final class MockExpenseRepository: ExpenseRepository {
    private(set) var inserted: [Expense] = []
    private(set) var deleted: [Expense] = []

    func insert(_ expense: Expense) {
        inserted.append(expense)
    }

    func delete(_ expense: Expense) {
        deleted.append(expense)
    }
}
