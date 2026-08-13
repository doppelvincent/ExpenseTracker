//
//  AddExpenseViewModel.swift
//  ExpenseTracker
//

import Foundation

@MainActor
@Observable
final class AddExpenseViewModel {
    var name = ""
    var date = Date.now
    var value: Double = 0.0
    var repeatStartDate = Date.now
    var repeatEndDate = Date.now
    var isRepeating = false
    var repetitionFrequency: RepetitionFrequencyEnum = .daily

    private let repository: ExpenseRepository
    private let generator: RepeatingExpenseGenerator

    init(repository: ExpenseRepository, generator: RepeatingExpenseGenerator = RepeatingExpenseGenerator()) {
        self.repository = repository
        self.generator = generator
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && value > 0
    }

    func save() {
        if isRepeating {
            saveRepeatingExpense()
        } else {
            saveSingleExpense()
        }
    }

    private func saveSingleExpense() {
        repository.insert(Expense(name: name, date: date, value: value))
    }

    private func saveRepeatingExpense() {
        let expenses = generator.makeExpenses(
            name: name,
            value: value,
            from: repeatStartDate,
            to: repeatEndDate,
            frequency: repetitionFrequency
        )
        repository.insert(contentsOf: expenses)
    }
}
