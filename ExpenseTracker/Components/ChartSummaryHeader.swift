//
//  ChartSummaryHeader.swift
//  ExpenseTracker
//
//  Title / subtitle / total header shown at the top of a chart card.
//

import SwiftUI

struct ChartSummaryHeader: View {
    let title: String
    let subtitle: String
    let amount: Double

    private let currencyFormatter = CurrencyFormatter()

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(currencyFormatter.signedString(from: amount))
                .font(.title)
                .fontWeight(.semibold)
                .foregroundStyle(amount >= 0 ? Color.green : Color.red)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
