import SwiftUI
import SwiftData
import Charts
import UserNotifications

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date) private var expenses: [Expense]
    @State private var expenseToEdit: Expense?
    @State private var isNotificationSet = false
    @State private var showAlertDatePicker = false
    @State private var selectedAlertTime: Date = Date()
    
    @State private var selectedYear: Int? = nil
    let monthLabels = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    VStack {
                        Button {
                            if isNotificationSet {
                                UNUserNotificationCenter
                                    .current()
                                    .removePendingNotificationRequests(
                                        withIdentifiers: ["expenseReminder"]
                                    )
                                isNotificationSet = false
                            } else {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    showAlertDatePicker.toggle()
                                    selectedAlertTime = Date()
                                }
                                
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Text(isNotificationSet ? "Remove reminder" : "Add reminder")
                                Image(systemName: isNotificationSet ? "bell.slash" : "bell")
                            }
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(isNotificationSet ? .red : .blue)
                        .padding(.bottom, 10)
                        
                        if isNotificationSet {
                            Text("You will be reminded every day at \(formattedTime(for: selectedAlertTime))")
                                .foregroundStyle(.secondary)
                                .font(.footnote)
                        } else {
                            Text("You can set the time you want to be reminded")
                                .foregroundStyle(.secondary)
                                .font(.footnote)
                        }
                        
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.1))
                    )
                    .padding()
                    
                    
                    if !expenses.isEmpty {
                        YearFilterChip(expenses: expenses, selectedYear: $selectedYear)
                        
                        if let selectedYear = selectedYear {
                            let maxExpense = maxTotalExpense(for: selectedYear)
                            let totalExpenseForYear = totalExpense(for: selectedYear)
                            
                            Text("Total Expense for \(String(selectedYear)): \(totalExpenseForYear, specifier: "%.2f") €")
                                .font(.headline)
                                .padding(.top, 10)
                            
                            Chart {
                                ForEach(1...12, id: \.self) { month in
                                    let totalExpense = totalExpense(for: month, in: selectedYear)
                                    let opacity = max(0.3, min(totalExpense / maxExpense, 0.7))
                                    
                                    BarMark (
                                        x: .value("Month", monthLabels[month - 1]),
                                        y: .value("Expense", totalExpense)
                                    )
                                    .foregroundStyle(Color.blue.opacity(opacity))
                                }
                            }
                            .padding([.leading, .trailing, .bottom], 8)
                            .frame(height: 200)
                            .chartXAxis {
                                AxisMarks(values: monthLabels) { value in
                                    AxisGridLine()
                                    AxisTick()
                                    AxisValueLabel {
                                        if let month = value.as(String.self) {
                                            Text("\(month)")
                                        }
                                    }
                                    .foregroundStyle(.primary)
                                }
                            }
                            
                        } else {
                            let years = Set(expenses.map { Calendar.current.component(.year, from: $0.date) }).sorted()
                            
                            Chart {
                                ForEach(years, id: \.self) { year in
                                    let totalExpense = totalExpense(for: year)
                                    
                                    BarMark (
                                        x: .value("Year", String(year)),
                                        y: .value("Total Expense", totalExpense)
                                    )
                                    .foregroundStyle(Color.blue.opacity(0.7))
                                    .annotation(position: .top) {
                                        Text("\(totalExpense, specifier: "%.2f") €")
                                            .font(.caption)
                                    }
                                }
                            }
                            .padding([.leading, .trailing, .bottom], 8)
                            .frame(height: 200)
                            .chartXAxis {
                                AxisMarks(preset: .aligned) { value in
                                    AxisGridLine()
                                    AxisTick()
                                    AxisValueLabel {
                                        if let yearString = value.as(String.self) {
                                            Text(yearString)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    
                    ExpenseList(expenses: filteredExpenses())
                }
                .onAppear {
                    checkPendingNotification()
                }
                
                
                if showAlertDatePicker {
                    AddAlertSheet(
                        selectedAlertTime: $selectedAlertTime,
                        isNotificationSet: $isNotificationSet,
                        showAlertDatePicker: $showAlertDatePicker
                    )
                }
            }
            
        }
    }
    
    private func checkPendingNotification() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            if requests.contains(where: { $0.identifier == "expenseReminder" }) {
                let relevantRequest = requests.first(where: { $0.identifier == "expenseReminder" })
                let trigger = relevantRequest?.trigger as? UNCalendarNotificationTrigger
                
                if let dateComponents = trigger?.dateComponents {
                    DispatchQueue.main.async {
                        isNotificationSet = true
                    }
                    
                    if let hour = dateComponents.hour, let minute = dateComponents.minute {
                        let calendar = Calendar.current
                        let now = Date()
                        
                        if let updatedTime = calendar.date(
                            bySettingHour: hour,
                            minute: minute,
                            second: 0,
                            of: now
                        ) {
                            selectedAlertTime = updatedTime
                        }
                    }
                }
                
            } else {
                isNotificationSet = false
                selectedAlertTime = Date()
            }
        }
    }
    
    private func formattedTime(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func filteredExpenses() -> [Expense] {
        if let selectedYear = selectedYear {
            return expenses.filter { Calendar.current.component(.year, from: $0.date) == selectedYear }
        } else {
            return expenses
        }
    }
    
    private func totalExpense(for month: Int, in year: Int?) -> Double {
        expenses
            .filter { expense in
                let expenseDate = expense.date
                let expenseMonth = Calendar.current.component(.month, from: expenseDate)
                let expenseYear = Calendar.current.component(.year, from: expenseDate)
                return expenseMonth == month && (year == nil || expenseYear == year)
            }
            .reduce(0) { $0 + $1.value }
    }
    
    private func totalExpense(for year: Int) -> Double {
        expenses
            .filter { expense in
                Calendar.current.component(.year, from: expense.date) == year
            }
            .reduce(0) { $0 + $1.value }
    }
    
    private func maxTotalExpense(for year: Int?) -> Double {
        (1...12).map { month in
            totalExpense(for: month, in: year)
        }.max() ?? 0
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
