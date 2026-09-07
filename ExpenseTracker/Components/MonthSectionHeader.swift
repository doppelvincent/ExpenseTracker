//
//  MonthSectionHeader.swift
//  ExpenseTracker
//
//  Header row for a month section in the entry list: a disclosure chevron,
//  the month title, and the month's net total coloured by sign.
//

import SwiftUI

struct MonthSectionHeader: View {
    let title: String
    let totalText: String
    /// Whether the month's net total is a surplus; drives the total's colour.
    let isPositive: Bool
    let isExpanded: Bool

    var body: some View {
        HStack {
            Image(systemName: "chevron.right")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .rotationEffect(.degrees(isExpanded ? 90 : 0))

            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)

            Spacer()

            Text(totalText)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(isPositive ? Color.green : Color.red)
                .monospacedDigit()
        }
        .textCase(nil)
        .padding(.vertical, 2)
    }
}
