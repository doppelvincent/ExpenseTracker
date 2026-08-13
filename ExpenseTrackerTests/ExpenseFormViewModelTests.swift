//
//  ExpenseFormViewModelTests.swift
//  ExpenseTrackerTests
//
//  Replaces AddExpenseViewModelTests: the form now covers create *and* edit,
//  both entry kinds, and the two edit scopes for a linked series.
//

import Testing
import Foundation
@testable import ExpenseTracker

@MainActor
@Suite("ExpenseFormViewModel")
struct ExpenseFormViewModelTests {
    private func makeViewModel(
        mode: ExpenseFormViewModel.Mode = .create,
        siblings: [Expense] = []
    ) -> (ExpenseFormViewModel, MockExpenseRepository) {
        let repository = MockExpenseRepository()
        let viewModel = ExpenseFormViewModel(
            mode: mode,
            repository: repository,
            generator: RepeatingExpenseGenerator(calendar: TestSupport.calendar),
            siblingsProvider: { _ in siblings }
        )
        return (viewModel, repository)
    }

    // MARK: - Validation

    @Test("canSave requires a non-blank name and a positive value")
    func canSave() {
        let (viewModel, _) = makeViewModel()

        #expect(viewModel.canSave == false)

        viewModel.name = "   "
        viewModel.value = 10
        #expect(viewModel.canSave == false)

        viewModel.name = "Lunch"
        viewModel.value = 0
        #expect(viewModel.canSave == false)

        viewModel.value = 12.5
        #expect(viewModel.canSave == true)
    }

    // MARK: - Create

    @Test("Saving a non-repeating entry inserts exactly one expense")
    func saveSingle() {
        let (viewModel, repository) = makeViewModel()
        viewModel.name = "Lunch"
        viewModel.value = 12.5
        viewModel.isRepeating = false

        viewModel.save()

        #expect(repository.inserted.count == 1)
        #expect(repository.inserted.first?.displayName == "Lunch")
        #expect(repository.inserted.first?.amount == 12.5)
        #expect(repository.inserted.first?.kind == .expense)
        #expect(repository.inserted.first?.signedAmount == -12.5)
        #expect(repository.inserted.first?.belongsToSeries == false)
    }

    @Test("Saving an income entry stores a positive cash flow")
    func saveIncome() {
        let (viewModel, repository) = makeViewModel()
        viewModel.name = "Salary"
        viewModel.value = 2_000
        viewModel.kind = .income

        viewModel.save()

        #expect(repository.inserted.first?.kind == .income)
        #expect(repository.inserted.first?.signedAmount == 2_000)
    }

    @Test("Saving a repeating entry inserts one linked expense per occurrence")
    func saveRepeating() {
        let (viewModel, repository) = makeViewModel()
        viewModel.name = "Gym"
        viewModel.value = 5
        viewModel.isRepeating = true
        viewModel.repetitionFrequency = .daily
        viewModel.repeatStartDate = TestSupport.date(2024, 1, 1)
        viewModel.repeatEndDate = TestSupport.date(2024, 1, 7)

        viewModel.save()

        #expect(repository.inserted.count == 7)
        #expect(repository.inserted.allSatisfy { $0.displayName == "Gym" })

        let seriesIDs = Set(repository.inserted.compactMap(\.seriesID))
        #expect(seriesIDs.count == 1)
    }

    @Test("A repeating income series carries the kind onto every occurrence")
    func saveRepeatingIncome() {
        let (viewModel, repository) = makeViewModel()
        viewModel.name = "Salary"
        viewModel.value = 2_000
        viewModel.kind = .income
        viewModel.isRepeating = true
        viewModel.repetitionFrequency = .monthly
        viewModel.repeatStartDate = TestSupport.date(2024, 1, 1)
        viewModel.repeatEndDate = TestSupport.date(2024, 3, 1)

        viewModel.save()

        #expect(repository.inserted.count == 3)
        #expect(repository.inserted.allSatisfy { $0.kind == .income })
    }

    // MARK: - Edit

    @Test("Editing prefills the form from the entry")
    func editPrefills() {
        let expense = TestSupport.income("Salary", TestSupport.date(2024, 5, 1), 1_500)
        let (viewModel, _) = makeViewModel(mode: .edit(expense))

        #expect(viewModel.name == "Salary")
        #expect(viewModel.value == 1_500)
        #expect(viewModel.kind == .income)
        #expect(viewModel.isEditing == true)
    }

    @Test("Editing writes back to the live entry without inserting")
    func editMutatesInPlace() {
        let expense = TestSupport.expense("Lunch", TestSupport.date(2024, 5, 1), 10)
        let (viewModel, repository) = makeViewModel(mode: .edit(expense))

        viewModel.name = "Dinner"
        viewModel.value = 22
        viewModel.kind = .income
        viewModel.date = TestSupport.date(2024, 6, 2)
        viewModel.save()

        #expect(expense.displayName == "Dinner")
        #expect(expense.amount == 22)
        #expect(expense.kind == .income)
        #expect(expense.day == TestSupport.date(2024, 6, 2))
        #expect(repository.inserted.isEmpty)
    }

    @Test("A standalone entry needs no scope prompt, a linked one does")
    func scopePrompt() {
        let standalone = TestSupport.expense("Lunch", TestSupport.date(2024, 5, 1), 10)
        let (standaloneVM, _) = makeViewModel(mode: .edit(standalone))
        #expect(standaloneVM.needsScopePrompt == false)

        let linked = TestSupport.expense("Gym", TestSupport.date(2024, 5, 1), 5, seriesID: UUID())
        let (linkedVM, _) = makeViewModel(mode: .edit(linked))
        #expect(linkedVM.needsScopePrompt == true)

        let (createVM, _) = makeViewModel()
        #expect(createVM.needsScopePrompt == false)
    }

    @Test("Editing this entry only leaves the rest of the series untouched")
    func editThisEntryOnly() {
        let seriesID = UUID()
        let edited = TestSupport.expense("Gym", TestSupport.date(2024, 1, 1), 5, seriesID: seriesID)
        let sibling = TestSupport.expense("Gym", TestSupport.date(2024, 1, 2), 5, seriesID: seriesID)
        let (viewModel, _) = makeViewModel(mode: .edit(edited), siblings: [edited, sibling])

        viewModel.name = "Yoga"
        viewModel.value = 9
        viewModel.save(scope: .thisEntry)

        #expect(edited.displayName == "Yoga")
        #expect(edited.amount == 9)
        #expect(sibling.displayName == "Gym")
        #expect(sibling.amount == 5)
    }

    @Test("Editing all in series propagates name, value and kind but keeps dates")
    func editAllInSeries() {
        let seriesID = UUID()
        let edited = TestSupport.expense("Gym", TestSupport.date(2024, 1, 1), 5, seriesID: seriesID)
        let sibling = TestSupport.expense("Gym", TestSupport.date(2024, 1, 2), 5, seriesID: seriesID)
        let (viewModel, _) = makeViewModel(mode: .edit(edited), siblings: [edited, sibling])

        viewModel.name = "Yoga"
        viewModel.value = 9
        viewModel.kind = .income
        viewModel.date = TestSupport.date(2024, 3, 3)
        viewModel.save(scope: .allInSeries)

        #expect(sibling.displayName == "Yoga")
        #expect(sibling.amount == 9)
        #expect(sibling.kind == .income)
        // Each occurrence keeps its own date.
        #expect(sibling.day == TestSupport.date(2024, 1, 2))
        #expect(edited.day == TestSupport.date(2024, 3, 3))
    }
}
