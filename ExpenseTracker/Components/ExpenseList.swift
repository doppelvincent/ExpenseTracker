import SwiftUI
import UserNotifications

struct ExpenseList: View {
    @Bindable var viewModel: ExpenseTrackerViewModel
    @State private var sectionExpansion: [String: Bool] = [:]

    var body: some View {
        List {
            ForEach(viewModel.groupExpensesByMonth(viewModel.filteredExpenses), id: \.key) { month, expensesInMonth in
                Section {
                    if isSectionExpanded(month) {
                        ForEach(expensesInMonth) { expense in
                            ExpenseCell(expense: expense)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    viewModel.expenseToEdit = expense
                                }
                                .contextMenu {
                                    ExpenseContextMenu(expense: expense, viewModel: viewModel)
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
                    }
                } header: {
                    sectionHeader(month: month, expensesInMonth: expensesInMonth)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                sectionExpansion[month] = !isSectionExpanded(month)
                            }
                        }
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
                .presentationDetents([.medium, .large])
        }
        .sheet(item: Binding(
            get: { viewModel.expenseToEdit },
            set: { viewModel.expenseToEdit = $0 }
        )) { expense in
            UpdateExpenseSheet(expense: expense)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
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
                Text("Are you sure you want to delete \"\(expense.name ?? "")\" (\(expense.value ?? 0, specifier: "%.2f") €)?")
            }
        }
    }

    private func isSectionExpanded(_ month: String) -> Bool {
        if let explicit = sectionExpansion[month] {
            return explicit
        }
        return isCurrentOrFuture(month: month)
    }

    private func isCurrentOrFuture(month: String) -> Bool {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        guard let date = formatter.date(from: month) else { return true }
        let calendar = Calendar.current
        let currentComponents = calendar.dateComponents([.year, .month], from: Date())
        guard let currentStart = calendar.date(from: currentComponents) else { return true }
        let sectionComponents = calendar.dateComponents([.year, .month], from: date)
        guard let sectionStart = calendar.date(from: sectionComponents) else { return true }
        return sectionStart >= currentStart
    }

    private func sectionHeader(month: String, expensesInMonth: [Expense]) -> some View {
        HStack {
            Image(systemName: "chevron.right")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .rotationEffect(.degrees(isSectionExpanded(month) ? 90 : 0))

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
