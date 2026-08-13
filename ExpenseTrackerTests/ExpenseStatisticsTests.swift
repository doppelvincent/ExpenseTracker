//
//  ExpenseStatisticsTests.swift
//  ExpenseTrackerTests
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

    @Test("Monthly total sums matching month and year")
    func monthlyTotal() {
        let stats = makeStatistics([
            TestSupport.expense("a", TestSupport.date(2024, 3, 5), 10),
            TestSupport.expense("b", TestSupport.date(2024, 3, 20), 15),
            TestSupport.expense("c", TestSupport.date(2024, 4, 1), 100),
            TestSupport.expense("d", TestSupport.date(2023, 3, 1), 100),
        ])

        #expect(stats.total(forMonth: 3, in: 2024) == 25)
        #expect(stats.total(forMonth: 3, in: nil) == 125)
    }

    @Test("Yearly total sums all expenses in the year")
    func yearlyTotal() {
        let stats = makeStatistics([
            TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10),
            TestSupport.expense("b", TestSupport.date(2024, 12, 1), 40),
            TestSupport.expense("c", TestSupport.date(2023, 1, 1), 999),
        ])

        #expect(stats.total(forYear: 2024) == 50)
    }

    @Test("Max monthly total finds the largest month")
    func maxMonthlyTotal() {
        let stats = makeStatistics([
            TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10),
            TestSupport.expense("b", TestSupport.date(2024, 2, 1), 30),
            TestSupport.expense("c", TestSupport.date(2024, 2, 2), 30),
        ])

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

    @Test("Static total sums amounts, treating missing values as zero")
    func staticTotal() {
        let expenses = [
            TestSupport.expense("a", TestSupport.date(2024, 1, 1), 10),
            Expense(name: "b", date: TestSupport.date(2024, 1, 2), value: nil),
        ]

        #expect(ExpenseStatistics.total(of: expenses) == 10)
    }
}
