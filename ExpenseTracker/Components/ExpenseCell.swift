//
//  ExpenseCell.swift
//  ExpenseTracker
//
//  A single row in the entry list: a tinted kind badge, the name over its
//  date, and the signed amount coloured red (expense) or green (income).
//

import SwiftUI

struct ExpenseCell: View {
    let expense: Expense

    private let currencyFormatter = CurrencyFormatter()

    private var kind: EntryKind { expense.kind }

    var body: some View {
        HStack(spacing: 12) {
            badge

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.displayName)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(expense.day, format: .dateTime.day().month(.abbreviated).year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(currencyFormatter.signedString(from: expense.signedAmount))
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(kind.color)
                .monospacedDigit()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private var badge: some View {
        Image(systemName: kind.systemImage)
            .font(.footnote.weight(.bold))
            .foregroundStyle(kind.color)
            .frame(width: 32, height: 32)
            .background(kind.color.opacity(0.15), in: Circle())
    }
}
