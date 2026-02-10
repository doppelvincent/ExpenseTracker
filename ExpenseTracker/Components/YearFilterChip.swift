//
//  YearFilterChip.swift
//  ExpenseTracker
//

import SwiftUI

struct YearFilterChip: View {
    let availableYears: [Int]
    @Binding var selectedYear: Int?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button {
                    selectedYear = nil
                } label: {
                    Text("All")
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(selectedYear == nil ? Color.blue : Color.gray.opacity(0.3))
                        .foregroundStyle(selectedYear == nil ? .white : .primary)
                        .cornerRadius(15)
                }

                ForEach(availableYears, id: \.self) { year in
                    Button {
                        selectedYear = year
                    } label: {
                        Text(String(year))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(selectedYear == year ? Color.blue : Color.gray.opacity(0.3))
                            .foregroundStyle(selectedYear == year ? .white : .primary)
                            .cornerRadius(15)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}
