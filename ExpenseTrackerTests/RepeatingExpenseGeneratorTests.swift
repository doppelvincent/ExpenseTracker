//
//  RepeatingExpenseGeneratorTests.swift
//  ExpenseTrackerTests
//

import Testing
import Foundation
@testable import ExpenseTracker

@Suite("RepeatingExpenseGenerator")
struct RepeatingExpenseGeneratorTests {
    private let generator = RepeatingExpenseGenerator(calendar: TestSupport.calendar)

    @Test("Daily generates one occurrence per day, inclusive")
    func daily() {
        let dates = generator.dates(
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 1, 5),
            frequency: .daily
        )
        #expect(dates.count == 5)
    }

    @Test("Weekly steps by seven days")
    func weekly() {
        let dates = generator.dates(
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 1, 29),
            frequency: .weekly
        )
        #expect(dates.count == 5) // Jan 1, 8, 15, 22, 29
    }

    @Test("Monthly steps by one month")
    func monthly() {
        let dates = generator.dates(
            from: TestSupport.date(2024, 1, 15),
            to: TestSupport.date(2024, 6, 15),
            frequency: .monthly
        )
        #expect(dates.count == 6)
    }

    @Test("Yearly steps by one year")
    func yearly() {
        let dates = generator.dates(
            from: TestSupport.date(2020, 1, 1),
            to: TestSupport.date(2024, 1, 1),
            frequency: .yearly
        )
        #expect(dates.count == 5)
    }

    @Test("Start equal to end yields a single occurrence")
    func singleDay() {
        let dates = generator.dates(
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 1, 1),
            frequency: .daily
        )
        #expect(dates.count == 1)
    }

    @Test("End before start yields nothing")
    func reversedRange() {
        let dates = generator.dates(
            from: TestSupport.date(2024, 1, 10),
            to: TestSupport.date(2024, 1, 1),
            frequency: .daily
        )
        #expect(dates.isEmpty)
    }

    @Test("makeExpenses copies name and value onto every occurrence")
    func makeExpenses() {
        let expenses = generator.makeExpenses(
            name: "Coffee",
            value: 3.5,
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 1, 3),
            frequency: .daily
        )

        #expect(expenses.count == 3)
        #expect(expenses.allSatisfy { $0.displayName == "Coffee" && $0.amount == 3.5 })
        #expect(expenses.allSatisfy { $0.kind == .expense })
    }

    @Test("All occurrences of one series share a single seriesID")
    func sharedSeriesID() {
        let expenses = generator.makeExpenses(
            name: "Coffee",
            value: 3.5,
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 1, 5),
            frequency: .daily
        )

        let ids = Set(expenses.compactMap(\.seriesID))
        #expect(expenses.count == 5)
        #expect(ids.count == 1)
        #expect(expenses.allSatisfy { $0.belongsToSeries })
    }

    @Test("Two separately generated series get different seriesIDs")
    func distinctSeriesIDs() {
        let first = generator.makeExpenses(
            name: "Rent",
            value: 900,
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 3, 1),
            frequency: .monthly
        )
        let second = generator.makeExpenses(
            name: "Rent",
            value: 900,
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 3, 1),
            frequency: .monthly
        )

        #expect(first.first?.seriesID != second.first?.seriesID)
    }

    @Test("The kind is carried onto every occurrence")
    func carriesKind() {
        let incomes = generator.makeExpenses(
            name: "Salary",
            value: 2_000,
            isIncome: true,
            from: TestSupport.date(2024, 1, 1),
            to: TestSupport.date(2024, 4, 1),
            frequency: .monthly
        )

        #expect(incomes.count == 4)
        #expect(incomes.allSatisfy { $0.kind == .income })
        #expect(incomes.allSatisfy { $0.signedAmount == 2_000 })
    }
}
