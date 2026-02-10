import SwiftUI
import SwiftData
import Charts

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date) private var expenses: [Expense]
    @State private var viewModel: ExpenseTrackerViewModel?

    var body: some View {
        Group {
            if let viewModel {
                contentView(viewModel: viewModel)
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = ExpenseTrackerViewModel(modelContext: modelContext)
            }
            viewModel?.expenses = expenses
            viewModel?.checkPendingNotification()
        }
        .onChange(of: expenses) { _, newExpenses in
            viewModel?.expenses = newExpenses
        }
    }

    private func contentView(viewModel: ExpenseTrackerViewModel) -> some View {
        NavigationStack {
            ZStack {
                TabView {
                    ExpenseList(viewModel: viewModel)
                        .tabItem {
                            Label("List", systemImage: "list.bullet")
                        }

                    ChartTabView(viewModel: viewModel)
                        .tabItem {
                            Label("Charts", systemImage: "chart.bar")
                        }
                }

                if viewModel.showAlertDatePicker {
                    AddAlertSheet(
                        selectedAlertTime: Binding(
                            get: { viewModel.selectedAlertTime },
                            set: { viewModel.selectedAlertTime = $0 }
                        ),
                        isNotificationSet: Binding(
                            get: { viewModel.isNotificationSet },
                            set: { viewModel.isNotificationSet = $0 }
                        ),
                        showAlertDatePicker: Binding(
                            get: { viewModel.showAlertDatePicker },
                            set: { viewModel.showAlertDatePicker = $0 }
                        )
                    )
                }
            }
        }
    }
}

// MARK: - Chart Tab

private struct ChartTabView: View {
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if !viewModel.expenses.isEmpty {
                    YearFilterChip(
                        availableYears: viewModel.availableYears,
                        selectedYear: Binding(
                            get: { viewModel.selectedYear },
                            set: { viewModel.selectedYear = $0 }
                        )
                    )

                    if let selectedYear = viewModel.selectedYear {
                        chartForYear(viewModel: viewModel, year: selectedYear)
                    } else {
                        chartAllYears(viewModel: viewModel)
                    }
                } else {
                    ContentUnavailableView(
                        label: { Label("No Data", systemImage: "chart.bar") },
                        description: { Text("Add expenses to see charts") }
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                }
            }
            .padding()
        }
        .navigationTitle("Charts")
        .navigationBarTitleDisplayMode(.large)
    }

    @ViewBuilder
    private func chartForYear(viewModel: ExpenseTrackerViewModel, year: Int) -> some View {
        let maxExpense = viewModel.maxTotalExpense(for: year)
        let totalExpenseForYear = viewModel.totalExpense(for: year)

        VStack(alignment: .leading, spacing: 8) {
            Text("Total Expense for \(String(year)): \(totalExpenseForYear, specifier: "%.2f") €")
                .font(.headline)

            Chart {
                ForEach(1...12, id: \.self) { month in
                    let totalExpense = viewModel.totalExpense(for: month, in: year)
                    let opacity = max(0.3, min(totalExpense / maxExpense, 0.7))

                    BarMark(
                        x: .value("Month", ExpenseTrackerViewModel.monthLabels[month - 1]),
                        y: .value("Expense", totalExpense)
                    )
                    .foregroundStyle(Color.blue.opacity(opacity))
                }
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: ExpenseTrackerViewModel.monthLabels) { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let month = value.as(String.self) {
                            Text(month)
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
        }
    }

    @ViewBuilder
    private func chartAllYears(viewModel: ExpenseTrackerViewModel) -> some View {
        let years = viewModel.availableYears

        VStack(alignment: .leading, spacing: 8) {
            Chart {
                ForEach(years, id: \.self) { year in
                    let totalExpense = viewModel.totalExpense(for: year)

                    BarMark(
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
                    .foregroundStyle(.primary)
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
