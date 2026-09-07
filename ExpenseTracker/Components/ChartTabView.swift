//
//  ChartTabView.swift
//  ExpenseTracker
//
//  The Charts tab: a spending overview across all years followed by a
//  per-year monthly breakdown. Data preparation lives here; rendering is
//  delegated to the reusable `ChartBarCard`.
//

import SwiftUI

struct ChartTabView: View {
    @Bindable var viewModel: ExpenseTrackerViewModel

    var body: some View {
        Group {
            if viewModel.expenses.isEmpty {
                ExpensesEmptyState { viewModel.isShowingItemSheet = true }
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        allYearsCard

                        Divider()

                        ForEach(viewModel.availableYears, id: \.self) { year in
                            yearCard(for: year)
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

    private var allYearsCard: some View {
        let years = viewModel.availableYears
        let data = years.map { year in
            ChartBarDatum(label: String(year), value: viewModel.totalExpense(for: year))
        }
        let grandTotal = data.reduce(0) { $0 + $1.value }

        return ChartBarCard(
            title: "All years",
            subtitle: "Net across \(years.count) year\(years.count == 1 ? "" : "s")",
            total: grandTotal,
            data: data,
            topOpacity: 0.9,
            showsValueAnnotations: true
        )
    }

    private func yearCard(for year: Int) -> some View {
        let peak = viewModel.maxTotalExpense(for: year)
        let data = (1...12).map { month -> ChartBarDatum in
            let value = viewModel.totalExpense(for: month, in: year)
            // Net totals can be negative, so intensity follows the magnitude.
            let ratio = peak > 0 ? abs(value) / peak : 0
            return ChartBarDatum(
                label: ExpenseStatistics.monthLabels[month - 1],
                value: value,
                intensity: max(0.4, min(ratio, 1.0))
            )
        }

        return ChartBarCard(
            title: "\(year)",
            subtitle: "Net cash flow",
            total: viewModel.totalExpense(for: year),
            data: data
        )
    }
}
