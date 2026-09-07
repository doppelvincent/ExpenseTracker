//
//  ExpenseRepository.swift
//  ExpenseTracker
//
//  Abstraction over the expense write path. View models depend on this
//  protocol rather than a concrete SwiftData ModelContext, which lets them be
//  unit-tested with a lightweight mock.
//
//  Reactive reads still flow through SwiftData's @Query in the views; this
//  protocol covers mutations only.
//

import Foundation

@MainActor
protocol ExpenseRepository {
    func insert(_ expense: Expense)
    func insert(contentsOf expenses: [Expense])
    func delete(_ expense: Expense)
    func delete(contentsOf expenses: [Expense])
}

extension ExpenseRepository {
    func insert(contentsOf expenses: [Expense]) {
        expenses.forEach { insert($0) }
    }

    func delete(contentsOf expenses: [Expense]) {
        expenses.forEach { delete($0) }
    }
}
