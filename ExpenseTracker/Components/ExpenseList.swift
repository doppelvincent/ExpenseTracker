import SwiftUI
import UserNotifications

struct ExpenseList: View {
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some View {
        List {
                ForEach(viewModel.groupExpensesByMonth(viewModel.filteredExpenses), id: \.key) { month, expensesInMonth in
                    Section(header: HStack {
                        Text(month)
                        Spacer()
                        Text("Total: \(viewModel.totalFormatted(for: expensesInMonth))")
                    }) {
                        ForEach(expensesInMonth) { expense in
                            ExpenseCell(expense: expense)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        viewModel.expenseToDelete = expense
                                        viewModel.showAlertBeforeDeleting = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .onTapGesture {
                                    viewModel.expenseToEdit = expense
                                }
                        }
                    }
                }
            }
            .navigationTitle("Expenses")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: Binding(
                get: { viewModel.isShowingItemSheet },
                set: { viewModel.isShowingItemSheet = $0 }
            )) {
                AddExpenseSheet()
            }
            .sheet(item: Binding(
                get: { viewModel.expenseToEdit },
                set: { viewModel.expenseToEdit = $0 }
            )) { expense in
                UpdateExpenseSheet(expense: expense)
                    .presentationDetents([.fraction(0.5)])
            }
            .toolbar {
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
            .overlay {
                if viewModel.filteredExpenses.isEmpty {
                    ContentUnavailableView(
                        label: {
                            Label("No Expenses", systemImage: "list.bullet.clipboard")
                        },
                        description: {
                            Text("Start adding expenses to your list")
                            Text("\"A budget is telling your money where to go instead of wondering where it went.\" - anonymous")
                                .font(.caption)
                                .italic()
                        },
                        actions: {
                            Button("Add Expense") {
                                viewModel.isShowingItemSheet = true
                            }
                        }
                    )
                    .offset(y: -60)
                }
            }
            .alert("Delete expense", isPresented: Binding(
                get: { viewModel.showAlertBeforeDeleting },
                set: { viewModel.showAlertBeforeDeleting = $0 }
            )) {
                Button("Delete", role: .destructive) {
                    if let expense = viewModel.expenseToDelete {
                        withAnimation {
                            viewModel.deleteExpense(expense)
                        }
                    }
                }
                Button("Cancel", role: .cancel) {
                    viewModel.expenseToDelete = nil
                }
            } message: {
                if let expense = viewModel.expenseToDelete {
                    Text("Are you sure you want to delete the expense \"\(expense.name)\" for \(expense.value, specifier: "%.2f") EUR?")
                }
            }
    }
}
