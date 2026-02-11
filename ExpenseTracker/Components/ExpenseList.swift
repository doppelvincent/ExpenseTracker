import SwiftUI
import UserNotifications

struct ExpenseList: View {
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some View {
        List {
            ForEach(viewModel.groupExpensesByMonth(viewModel.filteredExpenses), id: \.key) { month, expensesInMonth in
                Section {
                    ForEach(expensesInMonth) { expense in
                        ExpenseCell(expense: expense)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewModel.expenseToEdit = expense
                            }
                            .contextMenu {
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
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.expenseToDelete = expense
                                    viewModel.showAlertBeforeDeleting = true
                                } label: {
                                    Image(systemName: "trash")
                                }
                                Button() {
                                    viewModel.expenseToEdit = expense
                                } label: {
                                    Image(systemName: "pencil")
                                }
                                .tint(Color.blue)
                            }
                    }
                } header: {
                    sectionHeader(month: month, expensesInMonth: expensesInMonth)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Expenses")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: Binding(
            get: { viewModel.isShowingItemSheet },
            set: { viewModel.isShowingItemSheet = $0 }
        )) {
            AddExpenseSheet()
                .presentationDetents([.large])
        }
        .sheet(item: Binding(
            get: { viewModel.expenseToEdit },
            set: { viewModel.expenseToEdit = $0 }
        )) { expense in
            UpdateExpenseSheet(expense: expense)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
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
                emptyState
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
                Text("Are you sure you want to delete \"\(expense.name)\" (\(expense.value, specifier: "%.2f") €)?")
            }
        }
    }

    private func sectionHeader(month: String, expensesInMonth: [Expense]) -> some View {
        HStack {
            Text(month)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)

            Spacer()

            Text(viewModel.totalFormatted(for: expensesInMonth))
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .textCase(nil)
        .padding(.vertical, 2)
    }

    private var emptyState: some View {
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
                Button {
                    viewModel.isShowingItemSheet = true
                } label: {
                    Label("Add expense", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
            }
        )
        .offset(y: -40)
    }
}
