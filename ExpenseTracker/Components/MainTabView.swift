//
//  MainTabView.swift
//  ExpenseTracker
//
//  The app's tab shell (List + Charts) plus the reminder sheet. Extracted from
//  ContentView so that view is left as a thin loading/welcome gate.
//

import SwiftUI

struct MainTabView: View {
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some View {
        TabView {
            NavigationStack {
                ExpenseList(viewModel: viewModel)
                    .toolbar {
                        ActionToolbars(viewModel: viewModel)
                    }
            }
            .tabItem {
                Label("List", systemImage: "list.bullet")
            }

            NavigationStack {
                ChartTabView(viewModel: viewModel)
                    .toolbar {
                        ActionToolbars(viewModel: viewModel, showFilterToolbar: false)
                    }
            }
            .tabItem {
                Label("Charts", systemImage: "chart.bar")
            }
        }
        .sheet(isPresented: $viewModel.showAlertDatePicker) {
            AddAlertSheet(viewModel: viewModel)
                .presentationDetents([.medium])
        }
        // Presented here rather than on the list so the "+" button works from
        // the charts tab too.
        .fullScreenCover(isPresented: $viewModel.isShowingItemSheet) {
            ExpenseFormView(mode: .create)
        }
        .fullScreenCover(item: $viewModel.expenseToEdit) { expense in
            ExpenseFormView(
                mode: .edit(expense),
                siblingsProvider: { viewModel.siblings(of: $0) }
            )
        }
    }
}
