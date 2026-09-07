//
//  AddAlertSheet.swift
//  ExpenseTracker
//

import SwiftUI

struct AddAlertSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Choose when you want to be reminded to log your expenses.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                DatePicker(
                    "Time",
                    selection: $viewModel.selectedAlertTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()

                Spacer(minLength: 0)
            }
            .padding(.top, 8)
            .navigationTitle("Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.red)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let time = viewModel.selectedAlertTime
                        Task { await viewModel.scheduleReminder(at: time) }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
