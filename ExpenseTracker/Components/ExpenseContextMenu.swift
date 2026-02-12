//
//  ExpenseContextMenu.swift
//  ExpenseTracker
//
//  Created by work on 12.02.26.
//

import SwiftUI

struct ExpenseContextMenu: View {
    @Bindable var expense: Expense
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some View {
        Button {
            viewModel.expenseToEdit = expense
        } label: {
            Label("Edit", systemImage: "pencil")
        }
        Button(role: .destructive) {
            viewModel.expenseToDelete = expense
            viewModel.showAlertBeforeDeleting = true
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }
}
