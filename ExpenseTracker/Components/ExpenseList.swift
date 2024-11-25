import SwiftUI
import UserNotifications

struct ExpenseList: View {
    @Environment(\.modelContext) private var modelContext
    let expenses: [Expense]
    
    @State private var isShowingItemSheet = false
    @State private var expenseToEdit: Expense?
    @State private var showAlertBeforeDeleting: Bool = false
    @State private var expenseToDelete: Expense? // Track the expense to delete
    
    @Binding var isNotificationSet: Bool
    @Binding var showAlertDatePicker: Bool
    
    var body: some View {
        List {
            
            ForEach(groupExpensesByMonth(expenses: expenses), id: \.key) { month, expensesInMonth in
                Section(header: HStack {
                    Text(month)
                    Spacer()
                    Text("Total: \(getTotalExpensesFormatted(expenses: expensesInMonth))")
                }) {
                    ForEach(expensesInMonth) { expense in
                        ExpenseCell(expense: expense)
                            .swipeActions {
                                Button {
                                    expenseToDelete = expense
                                    showAlertBeforeDeleting = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .tint(.red)
                            }
                            .onTapGesture {
                                expenseToEdit = expense
                            }
                    }
                }
            }
        }
        .navigationTitle("Expenses")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $isShowingItemSheet, content: {
            AddExpenseSheet()
        })
        .sheet(item: $expenseToEdit) { expense in
            UpdateExpenseSheet(expense: expense)
                .presentationDetents([.fraction(0.5)])
        }
        .toolbar {
            if !expenses.isEmpty {
                Button {
                    isShowingItemSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .toolbar {
            if !isNotificationSet {
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showAlertDatePicker.toggle()
                    }
                } label: {
                    Image(systemName: "bell")
                }
            } else {
                Button {
                    UNUserNotificationCenter
                        .current()
                        .removePendingNotificationRequests(
                            withIdentifiers: ["expenseReminder"]
                        )
                    isNotificationSet = false
                } label: {
                    Image(systemName: "bell.slash")
                }
                .foregroundStyle(Color.red)
            }
        }
        .overlay {
            if expenses.isEmpty {
                ContentUnavailableView(label: {
                    Label("No Expenses", systemImage: "list.bullet.clipboard")
                }, description: {
                    Text("Start adding expenses to your list")
                    Text("\"A budget is telling your money where to go instead of wondering where it went.\" - anonymous")
                        .font(.caption)
                        .italic()
                }, actions: {
                    Button(action: { isShowingItemSheet = true }) {
                        Text("Add Expense")
                    }
                })
                .offset(y: -60)
            }
        }
        .alert(
            "Delete expense",
            isPresented: $showAlertBeforeDeleting
        ) {
            Button("Delete", role: .destructive) {
                if let expense = expenseToDelete {
                    deleteItem(expense: expense)
                }
            }
            Button("Cancel", role: .cancel) {
                expenseToDelete = nil
            }
        } message: {
            if let expense = expenseToDelete {
                Text("Are you sure you want to delete the expense \"\(expense.name)\" for \(expense.value, specifier: "%.2f") EUR?")
            }
        }
    }
    
    private func deleteItem(expense: Expense) {
        withAnimation {
            if let index = expenses.firstIndex(of: expense) {
                modelContext.delete(expenses[index])
            }
        }
    }
    
    private func groupExpensesByMonth(expenses: [Expense]) -> [(key: String, value: [Expense])] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM yyyy"
        
        let grouped = Dictionary(grouping: expenses) { expense -> Date in
            let components = Calendar.current.dateComponents([.year, .month], from: expense.date)
            return Calendar.current.date(from: components)!
        }
        
        let sortedGrouped = grouped.sorted { $0.key < $1.key }
        
        return sortedGrouped.map { (date, expenses) in
            (key: dateFormatter.string(from: date), value: expenses)
        }
    }
    
    private func getTotalExpensesFormatted(expenses: [Expense]) -> String {
        let total = expenses.reduce(0) { $0 + $1.value }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        
        return formatter.string(from: NSNumber(value: total)) ?? "€0.00"
    }
}
