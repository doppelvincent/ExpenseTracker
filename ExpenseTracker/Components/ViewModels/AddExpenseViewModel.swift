//
//  AddExpenseViewModel.swift
//  ExpenseTracker
//

import Foundation
import SwiftData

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

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && value > 0
    }

    func saveSingleExpense() {
        let expense = Expense(name: name, date: date, value: value)
        modelContext.insert(expense)
    }

    func saveRepeatingExpense() {
        var currentDate = resetTimeComponents(of: repeatStartDate)
        let endDate = resetTimeComponents(of: repeatEndDate)
        let calendar = Calendar.current
        let interval: DateComponents

        switch repetitionFrequency {
        case .daily:
            interval = DateComponents(day: 1)
        case .weekly:
            interval = DateComponents(weekOfYear: 1)
        case .monthly:
            interval = DateComponents(month: 1)
        case .yearly:
            interval = DateComponents(year: 1)
        }

        while currentDate <= endDate {
            let expense = Expense(name: name, date: currentDate, value: value)
            modelContext.insert(expense)
            currentDate = calendar.date(byAdding: interval, to: currentDate) ?? currentDate
        }
    }

    func save() {
        if isRepeating {
            saveRepeatingExpense()
        } else {
            saveSingleExpense()
        }
    }

    private func resetTimeComponents(of date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }
}
