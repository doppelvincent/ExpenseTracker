//
//  ExpenseFormViewModel.swift
//  ExpenseTracker
//
//  Backs the single entry form used for both creating and editing. It replaces
//  the old AddExpenseViewModel (create-only) and the ad-hoc bindings that the
//  edit sheet used to write straight into the model object.
//

import Foundation

@MainActor
@Observable
final class ExpenseFormViewModel {
    /// What the form is being used for.
    enum Mode {
        case create
        case edit(Expense)
    }

    /// Which entries an edit applies to when the entry belongs to a series.
    enum EditScope {
        case thisEntry
        case allInSeries
    }

    var name = ""
    var value: Double = 0.0
    var date = Date.now
    var kind: EntryKind = .expense
    var isRepeating = false
    var repetitionFrequency: RepetitionFrequencyEnum = .daily
    var repeatStartDate = Date.now
    var repeatEndDate = Date.now

    let mode: Mode

    private let repository: ExpenseRepository
    private let generator: RepeatingExpenseGenerator
    /// Supplies the other occurrences of a series. Injected because the loaded
    /// entries live in `ExpenseTrackerViewModel`, not in the repository.
    private let siblingsProvider: @MainActor (Expense) -> [Expense]

    init(
        mode: Mode = .create,
        repository: ExpenseRepository,
        generator: RepeatingExpenseGenerator = RepeatingExpenseGenerator(),
        siblingsProvider: @escaping @MainActor (Expense) -> [Expense] = { _ in [] }
    ) {
        self.mode = mode
        self.repository = repository
        self.generator = generator
        self.siblingsProvider = siblingsProvider

        if case .edit(let expense) = mode {
            name = expense.displayName
            value = expense.amount
            date = expense.day
            kind = expense.kind
        }
    }

    // MARK: - Derived State

    var isEditing: Bool {
        editedExpense != nil
    }

    var editedExpense: Expense? {
        if case .edit(let expense) = mode { return expense }
        return nil
    }

    /// True when saving should first ask whether to apply the change to the
    /// whole series.
    var needsScopePrompt: Bool {
        editedExpense?.belongsToSeries ?? false
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && value > 0
    }

    var title: String {
        isEditing ? "Edit transaction" : "New transaction"
    }

    var saveButtonTitle: String {
        isEditing ? "Save" : "Add"
    }

    // MARK: - Saving

    /// Persists the form. `scope` only applies in edit mode, and only matters
    /// for entries that belong to a series.
    func save(scope: EditScope = .thisEntry) {
        switch mode {
        case .create:
            if isRepeating {
                insertSeries()
            } else {
                insertSingle()
            }
        case .edit(let expense):
            apply(to: expense)
            guard scope == .allInSeries else { return }
            for sibling in siblingsProvider(expense) where sibling !== expense {
                sibling.applySeriesFields(from: expense)
            }
        }
    }

    private func insertSingle() {
        repository.insert(
            Expense(name: name, date: date, value: value, isIncome: kind.isIncome)
        )
    }

    private func insertSeries() {
        let expenses = generator.makeExpenses(
            name: name,
            value: value,
            isIncome: kind.isIncome,
            from: repeatStartDate,
            to: repeatEndDate,
            frequency: repetitionFrequency
        )
        repository.insert(contentsOf: expenses)
    }

    /// Writes the form's fields onto a live `@Model` object; SwiftData persists
    /// the change on its own.
    private func apply(to expense: Expense) {
        expense.name = name
        expense.value = value
        expense.date = date
        expense.isIncome = kind.isIncome
    }
}
