//
//  ExpenseListToolbars.swift
//  ExpenseTracker
//
//  Created by work on 12.02.26.
//

import SwiftUI

struct ExpenseListToolbars: ToolbarContent {
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Menu {
                Button {
                    viewModel.selectedYear = nil
                } label: {
                    if viewModel.selectedYear == nil {
                        Label("All years", systemImage: "checkmark")
                    } else {
                        Text("All years")
                    }
                }

                if !viewModel.availableYears.isEmpty {
                    Divider()
                    ForEach(viewModel.availableYears, id: \.self) { year in
                        Button {
                            viewModel.selectedYear = year
                        } label: {
                            if viewModel.selectedYear == year {
                                Label(String(year), systemImage: "checkmark")
                            } else {
                                Text(String(year))
                            }
                        }
                    }
                }
            } label: {
                Label(
                    viewModel.selectedYear.map { String($0) } ?? "All years",
                    systemImage: "line.3.horizontal.decrease.circle"
                )
                .labelStyle(.titleAndIcon)
            }
            .accessibilityLabel("Filter by year")
            .accessibilityHint("Select which year to show, or all years")
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                viewModel.isShowingItemSheet = true
            } label: {
                Label("Add Expense", systemImage: "plus")
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            if viewModel.isNotificationSet {
                Button {
                    viewModel.removeReminder()
                } label: {
                    Label("Remove reminder", systemImage: "bell.slash")
                }
                .foregroundStyle(Color.red)
            } else {
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        viewModel.showAlertDatePicker.toggle()
                    }
                } label: {
                    Label("Set reminder", systemImage: "bell")
                }
            }
        }
    }
}

