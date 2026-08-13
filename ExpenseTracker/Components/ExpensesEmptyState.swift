//
//  ExpensesEmptyState.swift
//  ExpenseTracker
//
//  Shared empty-state shown on both the list and charts screens when there are
//  no expenses yet. Previously this view was duplicated verbatim in both.
//

import SwiftUI

struct ExpensesEmptyState: View {
    var onAddExpense: () -> Void

    var body: some View {
        ContentUnavailableView(
            label: {
                Label("No expenses yet", systemImage: "tray")
            },
            description: {
                Text("Track where your money goes.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            },
            actions: {
                Button(action: onAddExpense) {
                    Label("Add expense", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
            }
        )
        .offset(y: -40)
    }
}
