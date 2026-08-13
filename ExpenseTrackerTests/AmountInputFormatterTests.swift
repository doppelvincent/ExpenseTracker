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

    @Test("Existing amounts render as editable comma decimals")
    func textForValue() {
        #expect(AmountInputFormatter.text(for: 12.5) == "12,50")
        #expect(AmountInputFormatter.text(for: 1234.56) == "1234,56")
    }

    @Test("Zero renders as empty text so the placeholder shows")
    func textForZero() {
        #expect(AmountInputFormatter.text(for: 0) == "")
    }

    @Test("Seeded text round-trips back through parse")
    func textRoundTrip() {
        let seeded = AmountInputFormatter.text(for: 12.5)
        #expect(AmountInputFormatter.sanitize(seeded) == seeded)
        #expect(AmountInputFormatter.parse(seeded) == 12.5)
    }
}
