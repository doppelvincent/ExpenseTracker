//
//  YearFilterChip.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 14.07.24.
//

import SwiftUI

struct YearFilterChip: View {
    let expenses: [Expense]
    @Binding var selectedYear: Int?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button(action: {
                    selectedYear = nil
                }) {
                    Text("All")
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(selectedYear == nil ? Color.blue : Color.gray.opacity(0.3))
                        .foregroundStyle(selectedYear == nil ? .white : .primary)
                        .cornerRadius(15)
                }
                
                ForEach(getUniqueYears(expenses: expenses), id: \.self) { year in
                    Button(action: {
                        selectedYear = year
                    }) {
                        Text("\(String(year))")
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
    
    
    private func getUniqueYears(expenses: [Expense]) -> [Int] {
        let years = expenses.map { Calendar.current.component(.year, from: $0.date) }
        return Array(Set(years)).sorted()
    }
}
