//
//  SwiftDataExpenseRepository.swift
//  ExpenseTracker
//
//  SwiftData-backed implementation of ExpenseRepository. Wraps a ModelContext
//  so the rest of the app never touches SwiftData directly for mutations.
//

import Foundation
import SwiftData

@MainActor
struct SwiftDataExpenseRepository: ExpenseRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func insert(_ expense: Expense) {
        modelContext.insert(expense)
    }

    func delete(_ expense: Expense) {
        modelContext.delete(expense)
    }
}
