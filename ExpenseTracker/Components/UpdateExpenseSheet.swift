//
//  UpdateExpenseSheet.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 14.07.24.
//

import SwiftUI

struct UpdateExpenseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State var calenderId: UUID = UUID()

    @Bindable var expense: Expense
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Expense", text: Binding(
                    get: { expense.name ?? "" },
                    set: { expense.name = $0 }
                ))
                DatePicker("Date", selection: Binding(
                    get: { expense.date ?? Date() },
                    set: { expense.date = $0 }
                ), displayedComponents: .date)
                .id(calenderId)
                .onChange(of: expense.date) { _, _ in
                    calenderId = UUID()
                }
                TextField("Value", value: Binding(
                    get: { expense.value ?? 0 },
                    set: { expense.value = $0 }
                ), format: .currency(code: AppConfiguration.currencyCode))
                    .keyboardType(.decimalPad)
            }
            .navigationTitle("Edit Expense")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Save") {
                        dismiss()
                    }
                }
            }
        }
    }
}
