import SwiftUI

struct ExpenseList: View {
    @Bindable var viewModel: ExpenseTrackerViewModel
    @State private var sectionExpansion: [String: Bool] = [:]
    @State private var editMode: EditMode = .inactive
    @State private var selectedExpenses = Set<Expense.ID>()
    @State private var showBatchDeleteAlert = false

    private var isSelecting: Bool { editMode == .active }

    var body: some View {
        List(selection: $selectedExpenses) {
            ForEach(viewModel.groupExpensesByMonth(viewModel.filteredExpenses)) { group in
                section(for: group)
            }
        }
        .environment(\.editMode, $editMode)
        .listStyle(.insetGrouped)
        .navigationTitle("Expenses")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { editToolbar }
        .safeAreaInset(edge: .bottom) {
            if isSelecting {
                SelectionDeleteBar(
                    selectedCount: selectedExpenses.count,
                    totalCount: viewModel.filteredExpenses.count,
                    onSelectAll: { selectedExpenses = Set(viewModel.filteredExpenses.map(\.id)) },
                    onDelete: { showBatchDeleteAlert = true }
                )
            }
        }
        .sheet(isPresented: $viewModel.isShowingItemSheet) {
            AddExpenseSheet()
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $viewModel.expenseToEdit) { expense in
            UpdateExpenseSheet(expense: expense)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .overlay {
            if viewModel.filteredExpenses.isEmpty {
                ExpensesEmptyState { viewModel.isShowingItemSheet = true }
            }
        }
        .alert("Delete expense", isPresented: $viewModel.showAlertBeforeDeleting) {
            Button("Delete", role: .destructive) {
                if let expense = viewModel.expenseToDelete {
                    withAnimation { viewModel.deleteExpense(expense) }
                }
            }
            Button("Cancel", role: .cancel) {
                viewModel.expenseToDelete = nil
            }
        } message: {
            if let expense = viewModel.expenseToDelete {
                Text("Are you sure you want to delete \"\(expense.displayName)\" (\(expense.amount, specifier: "%.2f") €)?")
            }
        }
        .alert("Delete \(selectedExpenses.count) expense\(selectedExpenses.count == 1 ? "" : "s")?",
               isPresented: $showBatchDeleteAlert) {
            Button("Delete", role: .destructive) {
                let toDelete = viewModel.expenses.filter { selectedExpenses.contains($0.id) }
                withAnimation {
                    viewModel.deleteExpenses(toDelete)
                    selectedExpenses.removeAll()
                    editMode = .inactive
                }
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private func section(for group: MonthGroup) -> some View {
        Section {
            if isSectionExpanded(group.title) {
                ForEach(group.expenses) { expense in
                    expenseRow(expense)
                }
            }
        } header: {
            MonthSectionHeader(
                title: group.title,
                totalText: viewModel.totalFormatted(for: group.expenses),
                isExpanded: isSectionExpanded(group.title)
            )
            .contentShape(Rectangle())
            .onTapGesture {
                guard !isSelecting else { return }
                withAnimation(.easeInOut(duration: 0.2)) {
                    sectionExpansion[group.title] = !isSectionExpanded(group.title)
                }
            }
        }
    }

    private func expenseRow(_ expense: Expense) -> some View {
        ExpenseCell(expense: expense)
            .contentShape(Rectangle())
            .onTapGesture {
                guard !isSelecting else { return }
                viewModel.expenseToEdit = expense
            }
            .contextMenu {
                if !isSelecting {
                    ExpenseContextMenu(expense: expense, viewModel: viewModel)
                }
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                Button(role: .destructive) {
                    viewModel.expenseToDelete = expense
                    viewModel.showAlertBeforeDeleting = true
                } label: {
                    Image(systemName: "trash")
                }
                Button {
                    viewModel.expenseToEdit = expense
                } label: {
                    Image(systemName: "pencil")
                }
                .tint(Color.blue)
            }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var editToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            if isSelecting {
                Button("Cancel") {
                    withAnimation {
                        editMode = .inactive
                        selectedExpenses.removeAll()
                    }
                }
            } else {
                Button("Edit") {
                    withAnimation { editMode = .active }
                }
                .disabled(viewModel.filteredExpenses.isEmpty)
            }
        }
    }

    // MARK: - Section Expansion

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
}
