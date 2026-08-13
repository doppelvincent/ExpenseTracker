//
//  AddExpenseViewModelTests.swift
//  ExpenseTrackerTests
//

import Testing
import Foundation
@testable import ExpenseTracker

@MainActor
@Suite("AddExpenseViewModel")
struct AddExpenseViewModelTests {
    private func makeViewModel() -> (AddExpenseViewModel, MockExpenseRepository) {
        let repository = MockExpenseRepository()
        let generator = RepeatingExpenseGenerator(calendar: TestSupport.calendar)
        let viewModel = AddExpenseViewModel(repository: repository, generator: generator)
        return (viewModel, repository)
    }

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

    @Test("Saving a non-repeating expense inserts exactly one")
    func saveSingle() {
        let (viewModel, repository) = makeViewModel()
        viewModel.name = "Lunch"
        viewModel.value = 12.5
        viewModel.isRepeating = false

        viewModel.save()

        #expect(repository.inserted.count == 1)
        #expect(repository.inserted.first?.displayName == "Lunch")
        #expect(repository.inserted.first?.amount == 12.5)
    }

    @Test("Saving a repeating expense inserts one per occurrence")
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
    }
}
