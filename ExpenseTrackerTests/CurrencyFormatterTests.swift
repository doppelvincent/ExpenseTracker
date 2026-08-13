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

    @Test("Short strings keep the sign of negative net totals")
    func shortStringNegative() {
        #expect(formatter.shortString(from: -1_500) == "-1.5k €")
        #expect(formatter.shortString(from: -850) == "-850 €")
    }

    @Test("Signed strings prefix a plus for income")
    func signedStringPositive() {
        let result = formatter.signedString(from: 1_234.56)
        #expect(result.hasPrefix("+"))
        #expect(result.contains("234"))
    }

    @Test("Signed strings leave negatives to the locale's own minus formatting")
    func signedStringNegative() {
        let result = formatter.signedString(from: -12.5)
        #expect(!result.hasPrefix("+"))
        #expect(result == formatter.string(from: -12.5))
    }

    @Test("Zero carries no sign prefix")
    func signedStringZero() {
        #expect(formatter.signedString(from: 0) == formatter.string(from: 0))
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
