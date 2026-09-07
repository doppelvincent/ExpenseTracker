//
//  ChartBarCard.swift
//  ExpenseTracker
//
//  A reusable card that renders a titled bar chart of net cash flow. Both the
//  "all years" and the per-year monthly charts are expressed through this one
//  component, replacing two near-identical builders that lived in ContentView.
//

import SwiftUI
import Charts

/// A single bar in a `ChartBarCard`.
struct ChartBarDatum: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
    /// Bar opacity (0...1). Used to fade lower months relative to the peak.
    var intensity: Double = 1
}

struct ChartBarCard: View {
    let title: String
    let subtitle: String
    let total: Double
    let data: [ChartBarDatum]
    /// Opacity at the top of each bar's gradient.
    var topOpacity: Double = 0.85
    /// When true, each bar is annotated with its value.
    var showsValueAnnotations: Bool = false

    private let currencyFormatter = CurrencyFormatter()
    private let cornerRadius: CGFloat = 16
    private let minHeight: CGFloat = 240

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ChartSummaryHeader(title: title, subtitle: subtitle, amount: total)

            Chart(data) { datum in
                BarMark(
                    x: .value("Category", datum.label),
                    y: .value("Amount", datum.value)
                )
                .foregroundStyle(barGradient(for: datum.value))
                .opacity(datum.intensity)
                .annotation(position: .top, spacing: 4) {
                    if showsValueAnnotations {
                        Text(currencyFormatter.shortString(from: datum.value))
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(minHeight: minHeight)
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 5)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.primary.opacity(0.12))
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(currencyFormatter.shortString(from: amount))
                                .font(.caption2)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .chartXAxis {
                AxisMarks(values: data.map(\.label)) { value in
                    AxisValueLabel {
                        if let label = value.as(String.self) {
                            Text(label)
                                .font(.caption2)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.top, 20)
        }
        .padding(20)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        )
    }

    /// Bars are coloured by sign: a positive net month is green, a negative
    /// one red.
    private func barGradient(for value: Double) -> LinearGradient {
        let color: Color = value >= 0 ? .green : .red
        return LinearGradient(
            colors: [color.opacity(0.5), color.opacity(topOpacity)],
            startPoint: .bottom,
            endPoint: .top
        )
    }
}
