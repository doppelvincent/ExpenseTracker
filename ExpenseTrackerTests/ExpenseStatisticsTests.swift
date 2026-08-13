//
//  ExpenseStatisticsTests.swift
//  ExpenseTrackerTests
//
//  Totals are net cash flow: income positive, expenses negative.
//

import Testing
import Foundation
@testable import ExpenseTracker

@Suite("ExpenseStatistics")
struct ExpenseStatisticsTests {
    private let calendar = TestSupport.calendar

    private func makeStatistics(_ expenses: [Expense]) -> ExpenseStatistics {
        ExpenseStatistics(expenses: expenses, calendar: calendar)
    }

    @Test("Available years are unique and ascending")
    func availableYears() {
        let stats = makeStatistics([
            TestSupport.expense("a", TestSupport.date(2024, 3, 1), 10),
            TestSupport.expense("b", TestSupport.date(2022, 6, 1), 10),
            TestSupport.expense("c", TestSupport.date(2024, 9, 1), 10),
        ])

        #expect(stats.availableYears == [2022, 2024])
    }

    @Test("Available years is empty with no expenses")
    func availableYearsEmpty() {
        #expect(makeStatistics([]).availableYears.isEmpty)
    }

    @Test("Filtering by year keeps only matching expenses")
    func filterByYear() {
        let stats = makeStatistics([
            TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10),
            TestSupport.expense("b", TestSupport.date(2023, 1, 1), 10),
        ])

        #expect(stats.filtered(byYear: 2024).count == 1)
        #expect(stats.filtered(byYear: nil).count == 2)
    }

    @Test("Monthly total is negative when only expenses exist")
    func monthlyTotal() {
        let stats = makeStatistics([
            TestSupport.expense("a", TestSupport.date(2024, 3, 5), 10),
            TestSupport.expense("b", TestSupport.date(2024, 3, 20), 15),
            TestSupport.expense("c", TestSupport.date(2024, 4, 1), 100),
            TestSupport.expense("d", TestSupport.date(2023, 3, 1), 100),
        ])

        #expect(stats.total(forMonth: 3, in: 2024) == -25)
        #expect(stats.total(forMonth: 3, in: nil) == -125)
    }

    @Test("Income offsets expenses within a month")
    func monthlyTotalWithIncome() {
        let stats = makeStatistics([
            TestSupport.income("salary", TestSupport.date(2024, 3, 1), 2_000),
            TestSupport.expense("rent", TestSupport.date(2024, 3, 2), 800),
            TestSupport.expense("food", TestSupport.date(2024, 3, 3), 200),
        ])

        #expect(stats.total(forMonth: 3, in: 2024) == 1_000)
    }

    @Test("Yearly total nets income against expenses")
    func yearlyTotal() {
        let stats = makeStatistics([
            TestSupport.income("salary", TestSupport.date(2024, 1, 1), 100),
            TestSupport.expense("b", TestSupport.date(2024, 12, 1), 40),
            TestSupport.expense("c", TestSupport.date(2023, 1, 1), 999),
        ])

        #expect(stats.total(forYear: 2024) == 60)
    }

    @Test("Yearly total can be negative when spending exceeds income")
    func yearlyTotalNegative() {
        let stats = makeStatistics([
            TestSupport.income("salary", TestSupport.date(2024, 1, 1), 50),
            TestSupport.expense("rent", TestSupport.date(2024, 2, 1), 120),
        ])

        #expect(stats.total(forYear: 2024) == -70)
    }

    @Test("Max monthly total compares magnitudes, ignoring sign")
    func maxMonthlyTotal() {
        let stats = makeStatistics([
            TestSupport.income("a", TestSupport.date(2024, 1, 1), 10),
            TestSupport.expense("b", TestSupport.date(2024, 2, 1), 30),
            TestSupport.expense("c", TestSupport.date(2024, 2, 2), 30),
        ])

        // February nets -60; January +10.
        #expect(stats.maxMonthlyTotal(inYear: 2024) == 60)
    }

    @Test("Grouping by month is chronological and complete")
    func groupedByMonth() {
        let stats = makeStatistics([
            TestSupport.expense("late", TestSupport.date(2024, 5, 1), 10),
            TestSupport.expense("early", TestSupport.date(2024, 1, 1), 10),
            TestSupport.expense("early2", TestSupport.date(2024, 1, 15), 10),
        ])

        let groups = stats.groupedByMonth()
        #expect(groups.count == 2)
        #expect(groups.first?.expenses.count == 2)   // January bucket
        #expect(groups.last?.expenses.count == 1)     // May bucket
        #expect(groups.first!.monthStart < groups.last!.monthStart)
    }

    @Test("Static total nets a collection, treating missing values as zero")
    func staticTotal() {
        let expenses = [
            TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10),
            Expense(name: "b", date: TestSupport.date(2024, 1, 2), value: nil),
        ]

        #expect(ExpenseStatistics.total(of: expenses) == -10)
    }

    @Test("Static total is positive when income dominates")
    func staticTotalPositive() {
        let entries = [
            TestSupport.income("salary", TestSupport.date(2024, 1, 1), 30),
            TestSupport.expense("lunch", TestSupport.date(2024, 1, 2), 12),
        ]

        #expect(ExpenseStatistics.total(of: entries) == 18)
    }

    @Test("Entries written before the income migration count as expenses")
    func legacyEntriesAreExpenses() {
        let legacy = Expense(name: "old", date: TestSupport.date(2024, 1, 1), value: 25)
        legacy.isIncome = nil

        #expect(legacy.kind == .expense)
        #expect(ExpenseStatistics.total(of: [legacy]) == -25)
    }
}
