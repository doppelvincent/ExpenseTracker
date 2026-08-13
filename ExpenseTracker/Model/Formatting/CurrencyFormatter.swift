//
//  CurrencyFormatter.swift
//  ExpenseTracker
//
//  Centralised currency formatting. Previously the same NumberFormatter setup
//  was duplicated in the view model and in ContentView; this type owns it once
//  and reuses a single cached formatter.
//

import Foundation

struct CurrencyFormatter {
    private let currencyCode: String
    private let formatter: NumberFormatter

    init(currencyCode: String = AppConfiguration.currencyCode) {
        self.currencyCode = currencyCode

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        self.formatter = formatter
    }

    /// A fully formatted currency string, e.g. `"€1,234.56"`.
    func string(from value: Double) -> String {
        formatter.string(from: NSNumber(value: value)) ?? "€0.00"
    }

    /// A currency string carrying an explicit sign, e.g. `"+€1,200.00"` for
    /// income. Negative values keep the locale's own minus formatting.
    func signedString(from value: Double) -> String {
        let formatted = string(from: value)
        return value > 0 ? "+\(formatted)" : formatted
    }

    /// A compact string suited to chart axes, e.g. `"1.2k €"`, `"850 €"` or
    /// `"-1.2k €"` for a negative net total.
    func shortString(from value: Double) -> String {
        let sign = value < 0 ? "-" : ""
        let magnitude = abs(value)

        if magnitude >= 1_000 {
            return sign + String(format: "%.1fk €", magnitude / 1_000)
        }
        return sign + String(format: "%.0f €", magnitude)
    }
}
