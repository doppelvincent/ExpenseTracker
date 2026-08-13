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

    /// A compact string suited to chart axes, e.g. `"1.2k €"` or `"850 €"`.
    func shortString(from value: Double) -> String {
        if value >= 1_000 {
            return String(format: "%.1fk €", value / 1_000)
        }
        return String(format: "%.0f €", value)
    }
}
