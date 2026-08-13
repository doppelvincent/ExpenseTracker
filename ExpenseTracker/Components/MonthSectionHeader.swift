//
//  MonthSectionHeader.swift
//  ExpenseTracker
//
//  Header row for a month section in the expense list: a disclosure chevron,
//  the month title, and the month's total.
//

import SwiftUI

struct MonthSectionHeader: View {
    let title: String
    let totalText: String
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
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .textCase(nil)
        .padding(.vertical, 2)
    }
}
