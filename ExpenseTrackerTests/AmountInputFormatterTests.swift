//
//  AmountInputFormatterTests.swift
//  ExpenseTrackerTests
//

import Testing
@testable import ExpenseTracker

@Suite("AmountInputFormatter")
struct AmountInputFormatterTests {
    @Test("Sanitize strips letters and stray symbols")
    func sanitizeRemovesNonNumeric() {
        #expect(AmountInputFormatter.sanitize("12a,5x0") == "12,50")
    }

    @Test("Sanitize allows only one decimal separator")
    func sanitizeSingleSeparator() {
        #expect(AmountInputFormatter.sanitize("12,5,7") == "12,57")
    }

    @Test("Sanitize caps digits after the separator at two")
    func sanitizeMaxDecimals() {
        #expect(AmountInputFormatter.sanitize("12,999") == "12,99")
    }

    @Test("Parse accepts comma and dot decimals")
    func parseAcceptsBothSeparators() {
        #expect(AmountInputFormatter.parse("12,50") == 12.5)
        #expect(AmountInputFormatter.parse("12.50") == 12.5)
    }

    @Test("Parse returns zero for empty or invalid input")
    func parseInvalid() {
        #expect(AmountInputFormatter.parse("") == 0)
        #expect(AmountInputFormatter.parse("abc") == 0)
    }
}
