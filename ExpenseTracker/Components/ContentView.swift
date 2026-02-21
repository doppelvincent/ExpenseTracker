import SwiftUI
import SwiftData
import Charts

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Expense.date) private var expenses: [Expense]
    @State private var viewModel: ExpenseTrackerViewModel?
    @State private var hasFinishedLoading = false
    @State private var showWelcomeOnNextActive = false

    private let welcomeDelaySeconds: Double = 0.5

    var body: some View {
        Group {
            if hasFinishedLoading, let viewModel {
                contentView(viewModel: viewModel)
            } else {
                WelcomeView()
            }
        }
        .animation(.easeInOut(duration: 0.35), value: hasFinishedLoading)
        .onAppear {
            runWelcomeFlow()
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .inactive, .background:
                showWelcomeOnNextActive = true
                hasFinishedLoading = false
            case .active:
                if showWelcomeOnNextActive {
                    showWelcomeOnNextActive = false
                    runWelcomeFlow()
                }
            @unknown default:
                break
            }
        }
        .onChange(of: expenses) { _, newExpenses in
            viewModel?.expenses = newExpenses
        }
    }

    private func runWelcomeFlow() {
        if viewModel == nil {
            viewModel = ExpenseTrackerViewModel(modelContext: modelContext)
        }
        viewModel?.expenses = expenses
        viewModel?.checkPendingNotification()

        Task {
            try? await Task.sleep(nanoseconds: UInt64(welcomeDelaySeconds * 1_000_000_000))
            await MainActor.run {
                hasFinishedLoading = true
            }
        }
    }

    private func contentView(viewModel: ExpenseTrackerViewModel) -> some View {
        ZStack {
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
                            ActionToolbars(
                                viewModel: viewModel,
                                showFilterToolbar: false
                            )
                        }
                }
                .tabItem {
                    Label("Charts", systemImage: "chart.bar")
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { viewModel.showAlertDatePicker },
            set: { viewModel.showAlertDatePicker = $0 }
        )) {
            AddAlertSheet(
                selectedAlertTime: Binding(
                    get: { viewModel.selectedAlertTime },
                    set: { viewModel.selectedAlertTime = $0 }
                ),
                isNotificationSet: Binding(
                    get: { viewModel.isNotificationSet },
                    set: { viewModel.isNotificationSet = $0 }
                )
            )
            .presentationDetents([.medium])
        }
    }
}

// MARK: - Chart Tab

private struct ChartTabView: View {
    @Bindable var viewModel: ExpenseTrackerViewModel

    private let chartCardCornerRadius: CGFloat = 16
    private let chartMinHeight: CGFloat = 240

    var body: some View {
        Group {
            if viewModel.expenses.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        chartCardAllYears(viewModel: viewModel)

                        Divider()

                        ForEach(viewModel.availableYears, id: \.self) { year in
                            chartCardForYear(viewModel: viewModel, year: year)
                            Divider()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationTitle("Charts")
        .scrollIndicators(.hidden)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var yearFilterSection: some View {
            YearFilterChip(
                availableYears: viewModel.availableYears,
                selectedYear: Binding(
                    get: { viewModel.selectedYear },
                    set: { viewModel.selectedYear = $0 }
                )
            )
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

    @ViewBuilder
    private func chartCardForYear(viewModel: ExpenseTrackerViewModel, year: Int) -> some View {
        let totalExpenseForYear = viewModel.totalExpense(for: year)
        let maxExpense = viewModel.maxTotalExpense(for: year)

        VStack(alignment: .leading, spacing: 0) {
            summaryHeader(
                title: "\(year)",
                subtitle: "Total spending",
                amount: totalExpenseForYear
            )

            Chart {
                ForEach(1...12, id: \.self) { month in
                    let totalExpense = viewModel.totalExpense(for: month, in: year)
                    let ratio = maxExpense > 0 ? totalExpense / maxExpense : 0
                    let intensity = max(0.4, min(ratio, 1.0))

                    BarMark(
                        x: .value("Month", ExpenseTrackerViewModel.monthLabels[month - 1]),
                        y: .value("Expense", totalExpense)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.accentColor.opacity(0.5),
                                Color.accentColor.opacity(0.85)
                            ],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .opacity(intensity)
                }
            }
            .frame(minHeight: chartMinHeight)
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 5)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.primary.opacity(0.12))
                    AxisValueLabel {
                        if let amount = value.as(Double.self), amount >= 0 {
                            Text(formatShortCurrency(amount))
                                .font(.caption2)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .chartXAxis {
                AxisMarks(values: ExpenseTrackerViewModel.monthLabels) { value in
                    AxisValueLabel {
                        if let month = value.as(String.self) {
                            Text(month)
                                .font(.caption2)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.top, 20)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: chartCardCornerRadius, style: .continuous))
    }

    @ViewBuilder
    private func chartCardAllYears(viewModel: ExpenseTrackerViewModel) -> some View {
        let years = viewModel.availableYears
        let grandTotal = years.reduce(0.0) { $0 + viewModel.totalExpense(for: $1) }

        VStack(alignment: .leading, spacing: 0) {
            summaryHeader(
                title: "All years",
                subtitle: "\(years.count) year\(years.count == 1 ? "" : "s")",
                amount: grandTotal
            )

            Chart {
                ForEach(years, id: \.self) { year in
                    let totalExpense = viewModel.totalExpense(for: year)

                    BarMark(
                        x: .value("Year", String(year)),
                        y: .value("Total", totalExpense)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.accentColor.opacity(0.5),
                                Color.accentColor.opacity(0.9)
                            ],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .annotation(position: .top, spacing: 4) {
                        Text(formatShortCurrency(totalExpense))
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(minHeight: chartMinHeight)
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 5)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.primary.opacity(0.12))
                    AxisValueLabel {
                        if let amount = value.as(Double.self), amount >= 0 {
                            Text(formatShortCurrency(amount))
                                .font(.caption2)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .chartXAxis {
                AxisMarks(values: years.map { String($0) }) { value in
                    AxisValueLabel {
                        if let yearString = value.as(String.self) {
                            Text(yearString)
                                .font(.caption2)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.top, 20)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: chartCardCornerRadius, style: .continuous))
    }

    private func summaryHeader(title: String, subtitle: String, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(formatCurrency(amount))
                .font(.title)
                .fontWeight(.semibold)
                .foregroundStyle(Color.accentColor)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "€0.00"
    }

    private func formatShortCurrency(_ value: Double) -> String {
        if value >= 1_000 {
            return String(format: "%.1fk €", value / 1_000)
        }
        return String(format: "%.0f €", value)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
