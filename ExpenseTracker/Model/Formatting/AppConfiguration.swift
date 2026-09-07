//
//  AppConfiguration.swift
//  ExpenseTracker
//
//  Single source of truth for app-wide configuration values. Centralising
//  these makes future changes (e.g. supporting another currency) a one-line
//  edit rather than a hunt across the codebase.
//

import Foundation

enum AppConfiguration {
    /// ISO 4217 currency code used for all monetary formatting.
    static let currencyCode = "EUR"
}
