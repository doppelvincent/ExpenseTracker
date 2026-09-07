//
//  ExpensesEmptyState.swift
//  ExpenseTracker
//
//  Shared empty-state shown on both the list and charts screens when there are
//  no entries yet. Previously this view was duplicated verbatim in both.
//

import SwiftUI

struct ExpensesEmptyState: View {
    var onAdd: () -> Void

    var body: some View {
        ContentUnavailableView(
            label: {
                Label("No entries yet", systemImage: "tray")
            },
            description: {
                Text("Track your income and where your money goes.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            },
            actions: {
                Button(action: onAdd) {
                    Label("New entry", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
            }
        )
        .offset(y: -40)
    }
}
