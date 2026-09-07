//
//  TestSupport.swift
//  ExpenseTrackerTests
//
//  Shared helpers for deterministic date construction across time zones.
//

import Foundation
@testable import ExpenseTracker

enum TestSupport {
    /// A fixed UTC Gregorian calendar so date-based assertions are stable
    /// regardless of the machine's locale/time zone.
    static var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        let components = DateComponents(year: year, month: month, day: day, hour: 12)
        return calendar.date(from: components)!
    }

    static func expense(
        _ name: String,
        _ date: Date,
        _ value: Double,
        isIncome: Bool = false,
        seriesID: UUID? = nil
    ) -> Expense {
        Expense(name: name, date: date, value: value, isIncome: isIncome, seriesID: seriesID)
    }

    static func income(_ name: String, _ date: Date, _ value: Double) -> Expense {
        expense(name, date, value, isIncome: true)
    }
}
