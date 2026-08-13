//
//  RepeatingExpenseGenerator.swift
//  ExpenseTracker
//
//  Pure generation of the individual expenses that make up a repeating
//  expense. Extracted from AddExpenseViewModel so the date-stepping logic can
//  be unit-tested without any persistence.
//

import Foundation

struct RepeatingExpenseGenerator {
    let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    /// The occurrence dates from `start` up to and including `end`, stepping by
    /// `frequency`. Dates are normalised to the start of the day. Returns an
    /// empty array when `end` precedes `start`.
    func dates(from start: Date, to end: Date, frequency: RepetitionFrequencyEnum) -> [Date] {
        var current = calendar.startOfDay(for: start)
        let last = calendar.startOfDay(for: end)
        guard current <= last else { return [] }

        var results: [Date] = []
        while current <= last {
            results.append(current)
            guard let next = calendar.date(byAdding: frequency.dateComponents, to: current) else { break }
            current = next
        }
        return results
    }

    /// Builds an `Expense` for every occurrence in the range. All occurrences
    /// share one `seriesID` so they can later be edited or deleted as a unit.
    func makeExpenses(
        name: String,
        value: Double,
        isIncome: Bool = false,
        from start: Date,
        to end: Date,
        frequency: RepetitionFrequencyEnum
    ) -> [Expense] {
        let seriesID = UUID()
        return dates(from: start, to: end, frequency: frequency).map {
            Expense(name: name, date: $0, value: value, isIncome: isIncome, seriesID: seriesID)
        }
    }
}
