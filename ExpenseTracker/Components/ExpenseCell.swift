//
//  ExpenseCell.swift
//  ExpenseTracker
//

import SwiftUI

struct ExpenseCell: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            dateBadge

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.name ?? "")
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(expense.value ?? 0, format: .currency(code: "EUR"))
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .monospacedDigit()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private var dateBadge: some View {
        Text(expense.date ?? Date(), format: .dateTime.month(.abbreviated).day())
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(.secondary)
            .frame(width: 44, alignment: .leading)
    }
}
