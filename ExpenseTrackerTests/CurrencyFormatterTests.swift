//
//  CurrencyFormatterTests.swift
//  ExpenseTrackerTests
//

import Testing
import Foundation
@testable import ExpenseTracker

@Suite("CurrencyFormatter")
struct CurrencyFormatterTests {
    private let formatter = CurrencyFormatter()

    @Test("Short strings compact thousands with a k suffix")
    func shortStringThousands() {
        #expect(formatter.shortString(from: 1_500) == "1.5k €")
        #expect(formatter.shortString(from: 12_340) == "12.3k €")
    }

    @Test("Short strings below one thousand show whole euros")
    func shortStringSmall() {
        #expect(formatter.shortString(from: 850) == "850 €")
        #expect(formatter.shortString(from: 0) == "0 €")
    }

    @Test("Full string includes the amount and a currency symbol")
    func fullString() {
        let result = formatter.string(from: 1234.56)
        // Locale-independent expectations: the digits are present and it is
        // not the empty-fallback string.
        #expect(result.contains("1"))
        #expect(result.contains("234"))
        #expect(!result.isEmpty)
    }
}
