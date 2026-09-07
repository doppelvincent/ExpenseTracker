//
//  AmountInputFormatter.swift
//  ExpenseTracker
//
//  Pure helpers for sanitising and parsing free-text currency input. Extracted
//  from AddExpenseSheet so the (previously untestable) logic can be unit-tested.
//

import Foundation

enum AmountInputFormatter {
    private static let maxDecimals = 2

    /// Keeps only digits, at most one comma/dot, and at most two digits after it.
    static func sanitize(_ input: String) -> String {
        var seenDecimal = false
        var digitsAfterDecimal = 0

        return input.filter { char in
            if char.isNumber {
                if seenDecimal {
                    guard digitsAfterDecimal < maxDecimals else { return false }
                    digitsAfterDecimal += 1
                }
                return true
            }
            if char == "," || char == "." {
                if seenDecimal { return false }
                seenDecimal = true
                return true
            }
            return false
        }
    }

    /// The editable text for an existing amount, e.g. `12.5` -> `"12,50"`.
    /// Zero maps to an empty string so the field shows its placeholder instead
    /// of a value the user did not type.
    static func text(for value: Double) -> String {
        guard value != 0 else { return "" }
        return String(format: "%.\(maxDecimals)f", value)
            .replacingOccurrences(of: ".", with: ",")
    }

    /// Parses user input to a number; accepts both "12,50" and "12.50".
    static func parse(_ input: String) -> Double {
        let normalized = input
            .replacingOccurrences(of: ",", with: ".")
            .filter { $0.isNumber || $0 == "." }
        let parts = normalized.split(separator: ".", omittingEmptySubsequences: false)
        if parts.count > 2 {
            return Double(parts.prefix(2).joined(separator: ".")) ?? 0
        }
        return Double(normalized) ?? 0
    }
}
